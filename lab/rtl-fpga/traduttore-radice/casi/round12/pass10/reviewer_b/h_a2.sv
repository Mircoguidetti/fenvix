module a2(input clk, input [69:0] a, b, input [6:0] sh, input c, output logic [69:0] q, output logic x, z, output logic [3:0] f, output logic [139:0] p);
 logic [70:0] d; always_comb begin d = {1'b0,a} - {1'b0,b}; x = d[70] ^ (sh==0); z = &{d[70],c} | (|d[69:64]); f = {d[70], d[69]^c, d==0, d[70]~^d[69]}; end
 always_ff @(posedge clk) if (d[70] != c) q <= q + (a << sh); else q <= $signed(a) >>> sh; assign p = $signed(a)*$signed(b); endmodule
