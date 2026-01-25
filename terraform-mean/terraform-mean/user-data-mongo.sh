#!/bin/bash
apt-get update -y
apt-get install -y mongodb
systemctl start mongod
systemctl enable mongod
echo "db.createUser({user: 'meanuser', pwd: 'meanpass', roles: ['readWrite', 'dbAdmin']})" | mongosh
