#!/usr/bin/env python3
"""Print a content digest of every Parquet table in a charmvz output directory.

  digest_tables.py OUT_DIR

One line per table: name, row count, SHA-256 over the Arrow IPC encoding of
its data read in fixed 1,000,000-row batches with schema metadata removed.
File bytes are not compared because the Parquet footer records the writing
library's version, which differs between the workstation and cluster builds;
the decoded data does not.
"""

import hashlib
import pathlib
import sys

import pyarrow as pa
import pyarrow.parquet as pq

out = pathlib.Path(sys.argv[1])
for path in sorted(out.glob("*.parquet")):
    f = pq.ParquetFile(path)
    schema = f.schema_arrow.remove_metadata()
    schema = pa.schema([fld.remove_metadata() for fld in schema])
    h = hashlib.sha256()
    for batch in f.iter_batches(batch_size=1_000_000):
        batch = pa.RecordBatch.from_arrays(batch.columns, schema=schema)
        sink = pa.BufferOutputStream()
        with pa.ipc.new_stream(sink, schema) as w:
            w.write_batch(batch)
        h.update(sink.getvalue().to_pybytes())
    print(f"{path.stem} {f.metadata.num_rows} {h.hexdigest()}")
