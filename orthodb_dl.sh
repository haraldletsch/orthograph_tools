#!/bin/bash

PREFIX=$1
LEVEL=$2
SPECIES=$3
THREADS=$4

mkdir -p ${PREFIX}_orthologs
mkdir -p tmp

echo "Querying OrthoDB..."

curl -s \
"https://data.orthodb.org/current/search?level=${LEVEL}&species=${SPECIES}&take=100000" \
-o tmp/query.json

grep -o '[0-9]\+at[0-9]\+' tmp/query.json | sort -u > tmp/orthogroups.txt

echo "Orthogroups retrieved:"
wc -l tmp/orthogroups.txt

EXPECTED=$(echo $SPECIES | tr ',' '\n' | wc -l)

download_and_check () {

OG=$1

curl -s \
"https://data.orthodb.org/current/fasta?id=${OG}&species=${SPECIES}" \
-o tmp/${OG}.fasta

N=$(grep -c "^>" tmp/${OG}.fasta)

if [ "$N" -eq "$EXPECTED" ]; then
    mv tmp/${OG}.fasta ${PREFIX}_orthologs/
else
    rm tmp/${OG}.fasta
fi

}

export -f download_and_check
export EXPECTED PREFIX SPECIES

cat tmp/orthogroups.txt | parallel -j ${THREADS} download_and_check {}

rm -r tmp

echo "Finished!"