module arr234(input clk, input [2:0] c, input [1:0] ad, ae, input [69:0] d, e, output logic [69:0] o, o2);
 logic [69:0] m [3]; logic [69:0] q [3];
 always_ff @(posedge clk) begin for (int i = 0; i < 3; i++) if (c[2]) q[i] <= m[i] + i; end always_comb begin o2 = '0; m[0] = '0; m[1] = '0; m[2] = q[2]; m[2'(m[2])] = m[ad ^ 1'b1]; if (c[2]) begin m[1][51:38] = e; m[ae][35:8] = (m[ad ^ 1'b1][69:4] + d); end o2 = d; m[ad ^ 1'b1] = (m[2'(m[2])] ^ m[ad + 1'b1][69:56]);  o = m[ad]; end
endmodule
