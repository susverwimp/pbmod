#!/usr/bin/env bash

rm -rf PBs/PB1
cp -R PBs/seed PBs/PB1

tmp=$(mktemp)
jq '.autostart = 0 | .save.filename = "Pitboss_BC-4000.CivBeyondSwordSave" | .webfrontend.url = "http://civ4-pitboss.clusterrace.com/pbspy/update" | .webfrontend.url_deprecated_php = "http://civ4-pitboss.clusterrace.com/pb/update.php"' PBs/PB1/pbSettings.json > "$tmp" && mv "$tmp" PBs/PB1/pbSettings.json

pyenv install 3.12.10 -s
pyenv shell 3.12.10

cd PBs
export "CIV4BTS_PATH=$HOME/civ4/Civilization IV Complete/Civ4/Beyond the Sword"
bash -c "python startPitboss.py 1"
cd ..

tmp=$(mktemp)
jq '.autostart = 1' \
   PBs/PB1/pbSettings.json > "$tmp" && mv "$tmp" PBs/PB1/pbSettings.json

ALTROOT_W2=`echo "Z:/altroot/_http_civ4-pitboss.clusterrace.com/pb/PBs/PB1" | sed -e 's/[\/]/\\\\\\\\\\\\\\\\/g' `
sed -i -e "s@pitbosssmtplogin=.*@pitbosssmtplogin=${ALTROOT_W2}@" "PBs/PB1/CivilizationIV.ini"

echo "PB1 is created successfully!"

pod_name=$(kubectl get pods -n gaming -o=jsonpath='{range .items..metadata}{.name}{"\n"}{end}' | grep civ4-pitboss)
echo "Run following commands:"
echo "  kubectl exec -it -n gaming $pod_name -- rm -rf /altroot/PBs/PB1"
echo "  kubectl cp PBs/PB1 gaming/$pod_name:/altroot/PBs/PB1"
echo "  kubectl delete pod $pod_name"