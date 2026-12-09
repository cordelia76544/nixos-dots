# Accept the quoted domain entries in Loyalsoldier/clash-rules.
# Stop the build if the provider changes this format.
NR == 1 && $0 == "payload:" { header = 1; next }
{
  if (!header || $0 !~ /^  - '[^']+'$/) exit 1
  domain = substr($0, 6, length($0) - 6)
  suffix = sub(/^\+\./, "", domain)
  if (domain !~ /^[A-Za-z0-9_-]+(\.[A-Za-z0-9_-]+)*$/) exit 1
  print (suffix ? "" : "-.") domain
  count++
}
END { if (!count) exit 1 }
