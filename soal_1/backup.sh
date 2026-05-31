#!/bin/bash

cd osboot

TIMESTAMP=$(date +%d%m%Y-%H%M%S)
BACKUP_NAME="farewell_backup_[${TIMESTAMP}].zip"

zip "$BACKUP_NAME" bzImage single.gz multi.gz farewell.iso

rm -f bzImage single.gz multi.gz farewell.iso

mv "$BACKUP_NAME" ..
cd ..
