# OrthoDB → Orthograph helper scripts

Two small Bash scripts to (1) download strictly complete orthogroups from [OrthoDB](https://www.orthodb.org/) for a chosen set of species and (2) convert them into an ortholog table plus a folder of orthogroup FASTA files, ready to be used as input when setting up an [Orthograph](https://github.com/mptrsen/Orthograph) ortholog set.

## Contents

| Script | Purpose |
|---|---|
| `orthodb_dl.sh` | Queries the OrthoDB API for orthogroups at a given taxonomic level and downloads the FASTA of each one, keeping only orthogroups that contain exactly as many sequences as species requested. |
| `prepare_orthograph_db.sh` | Parses the downloaded FASTA files and builds a tab-separated table (`OG`, `GeneID`, `Species`) and a folder with the orthogroup FASTA files. |

## Workflow

```
orthodb_dl.sh  ──►  <PREFIX>_orthologs/*.fasta  ──►  prepare_orthograph_db.sh  ──►  orthograph_db/
```

## Requirements

- Bash
- `curl`
- [GNU parallel](https://www.gnu.org/software/parallel/)
- `awk`, `grep`, `sort`, `tr`, `wc` (standard on Linux/macOS)
- Internet access to `data.orthodb.org`

## Usage

### 1. Download orthogroups

```bash
bash orthodb_dl.sh <PREFIX> <LEVEL> <SPECIES> <THREADS>
```

| Argument | Description |
|---|---|
| `PREFIX` | Name prefix; output goes to `<PREFIX>_orthologs/` |
| `LEVEL` | NCBI taxonomy ID of the OrthoDB level (e.g. `7147` for Diptera) |
| `SPECIES` | Comma-separated OrthoDB organism IDs, no spaces (e.g. `7227_0,7165_0,7159_0`) |
| `THREADS` | Number of parallel downloads |

Example:

```bash
bash orthodb_dl.sh diptera 7147 7227_0,7165_0,7159_0 8
```

What it does:

1. Queries OrthoDB (`/search`, up to 100,000 hits) for orthogroups at the given level containing the given species.
2. Extracts the orthogroup IDs (format `<number>at<number>`).
3. Downloads the FASTA of every orthogroup in parallel.
4. Keeps a file only if its number of sequences equals the number of species given; all others are discarded.
5. Removes the temporary `tmp/` folder.

**Output:** `<PREFIX>_orthologs/<OG>.fasta`, one file per retained orthogroup.

### 2. Prepare the Orthograph input

```bash
bash prepare_orthograph_db.sh <ORTHO_DIR> <PREFIX>
```

| Argument | Description |
|---|---|
| `ORTHO_DIR` | Folder with the orthogroup FASTA files (e.g. `diptera_orthologs`) |
| `PREFIX` | Name prefix for the output table |

Example:

```bash
bash prepare_orthograph_db.sh diptera_orthologs diptera
```

**Output** (created in the current directory):

```
orthograph_db/
├── diptera_orthologs.tsv   # OG <tab> GeneID <tab> Species
└── ogs/                    # copies of all orthogroup FASTA files
```

Example table:

```
OG              GeneID          Species
12345at7147     FBgn0000001     Drosophila melanogaster
12345at7147     AGAP000001      Anopheles gambiae
```

The gene ID and species name are read from the `pub_gene_id` and `organism_name` fields in the FASTA headers returned by OrthoDB. If a field is missing, `NA` is written.

## Notes and limitations

- **Completeness filter:** the check compares the number of sequences to the number of species. This normally yields single-copy orthogroups present in all species, but an orthogroup with duplicates in one species and a missing species would also pass. Check the output if strict one-to-one is essential.
- **Failed downloads:** a failed or empty download is treated like a failed filter and is silently dropped. Re-run the script if you suspect network problems.
- **Be considerate to the server:** use a moderate `THREADS` value.
- **Scope:** these scripts prepare the ortholog table and FASTA files only; they do not import anything into Orthograph itself. Follow the Orthograph documentation for the next steps.
- The scripts rely on the format of the OrthoDB FASTA headers and API; changes on the OrthoDB side may require updates.
- Re-running `prepare_orthograph_db.sh` overwrites the table of the same name, but files already in `orthograph_db/ogs/` from earlier runs are kept; clear that folder if you switch to a different orthogroup set.

## Citation

If you use OrthoDB data, please cite OrthoDB (Kuznetsov et al., *Nucleic Acids Res.*) and, if applicable, Orthograph (Petersen et al., *BMC Bioinformatics*, 2017). Check the respective websites for the current recommended references.

## License

MIT
