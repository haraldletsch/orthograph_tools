#!/bin/bash

ORTHO_DIR=$1
PREFIX=$2

mkdir -p orthograph_db
mkdir -p orthograph_db/ogs

TABLE=orthograph_db/${PREFIX}_orthologs.tsv

echo -e "OG\tGeneID\tSpecies" > $TABLE

for file in ${ORTHO_DIR}/*.fasta
do

OG=$(basename "$file" .fasta)

cp "$file" orthograph_db/ogs/

awk -v OG=$OG '
/^>/{

    header=$0
    gsub(/^>/,"",header)

    gene="NA"
    species="NA"

    # extract pub_gene_id (works for numbers and strings)
    if (match(header,/"pub_gene_id":"[^"]+"/)) {
        gene=substr(header,RSTART+15,RLENGTH-16)
    }

    # extract organism_name
    if (match(header,/"organism_name":"[^"]+"/)) {
        species=substr(header,RSTART+17,RLENGTH-18)
    }

    print OG"\t"gene"\t"species
}
' "$file" >> $TABLE

done

echo "Orthograph database prepared:"
echo "$TABLE"