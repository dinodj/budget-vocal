#!/usr/bin/env bash
# Vérifications de sécurité Budget Vocal — voir SECURITE.md
# Échoue (code 1) si une porte se rouvre.
set -u
cd "$(dirname "$0")/.." || exit 1
fail=0
check_absent() {
  if grep -niE "$1" index.html >/dev/null; then
    echo "❌ $2"
    grep -niE "$1" index.html | head -5
    fail=1
  else
    echo "✅ $2"
  fi
}
check_absent '[a-z0-9._%+-]+@(gmail|yahoo|hotmail|outlook|icloud)\.' "Aucune adresse e-mail personnelle dans le code"
check_absent 'api[_-]?key|secret|bearer|sk-[a-z0-9]' "Aucune clé d'API ni secret dans le code"
check_absent 'fetch\(|XMLHttpRequest|axios|supabase|firebase' "Aucun appel réseau ni base distante"
check_absent 'dangerouslySetInnerHTML|innerHTML|document\.write' "Aucune injection HTML directe"
# Chaque script externe doit porter une empreinte SRI
nb_scripts=$(grep -oE '<script[^>]*src="https://' index.html | wc -l)
nb_sri=$(grep -oE '<script[^>]*src="https://[^"]+"[^>]*integrity=' index.html | wc -l)
if [ "$nb_scripts" -eq "$nb_sri" ]; then
  echo "✅ $nb_scripts scripts externes, tous avec empreinte SRI"
else
  echo "❌ $nb_scripts scripts externes, seulement $nb_sri avec empreinte SRI"
  fail=1
fi
grep -q "Content-Security-Policy" index.html && echo "✅ CSP présente" || { echo "❌ CSP absente"; fail=1; }
grep -q "connect-src 'none'" index.html && echo "✅ Exfiltration réseau bloquée (connect-src 'none')" || { echo "❌ connect-src 'none' absent"; fail=1; }
exit $fail
