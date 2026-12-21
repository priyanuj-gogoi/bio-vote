import .constants_test show run-constants-tests
import .crypto_test show run-crypto-tests
import .full_test show run-full-firmware-tests
import .r307_test show run-r307-tests
import .secure_channel_test show run-secure-channel-tests
import .ui_test show run-ui-tests
import .vault_test show run-vault-tests

main:
  print "=== Running Bio-Vote Firmware Test Suite ==="
  run-constants-tests
  run-crypto-tests
  run-secure-channel-tests
  run-vault-tests
  run-r307-tests
  run-ui-tests
  run-full-firmware-tests
  print "=== All Bio-Vote firmware tests passed ==="
