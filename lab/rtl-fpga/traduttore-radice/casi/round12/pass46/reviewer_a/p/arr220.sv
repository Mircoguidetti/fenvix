module arr220(input clk, input [2:0] c, input [2:0] ad, ae, input [69:0] d, e, output logic [69:0] o, o2);
 logic [69:0] m [8]; logic [69:0] q [8];
 always_ff @(posedge clk) begin for (int i = 0; i < 8; i++) if (c[2]) q[i] <= m[i] + i; end always_comb begin o2 = '0; for (int i = 0; i < 8; i++) m[i] = q[i]; m[ad][47:9] = (m[3][69:34] ^ m[1][69:66]); m[ad] = m[0][67]; case (c[1:0]) 0: begin m[ad] = e; m[3'(m[3])] = d; end 2: m[ad ^ 1'b1][65:57] = d; default: m[ae][69:56] = (m[3][69:39] ^ m[3'(m[3])]); endcase  o = m[ad]; end
endmodule
