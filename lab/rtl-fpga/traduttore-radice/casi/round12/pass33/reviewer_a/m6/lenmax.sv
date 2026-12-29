module t(input clk, input [15:0] hdr, pay, crc, input [15:0] mtu, output logic ok, bad); wire [17:0] n = hdr + pay + crc; always_ff @(posedge clk) begin ok <= n == mtu; bad <= n > mtu; end endmodule
