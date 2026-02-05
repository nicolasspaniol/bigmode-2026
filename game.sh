#!/bin/sh

cat > main.lua <<'EOF'
require "src.game"
-- require "src.map_editor"
EOF

exec love . "$@"

