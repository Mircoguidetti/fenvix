module arr2(input clk, input [2:0] c, input [1:0] ad, ae, input [7:0] d, e, output logic [7:0] o, o2);
 logic [7:0] m [4]; logic [7:0] q [4];
 always_ff @(posedge clk) begin for (int i = 0; i < 4; i++) if (c[2]) q[i] <= m[i] + i; end always_comb begin o2 = '0; for (int i = 0; i < 4; i++) m[i] = d + i; for (int i = 0; i < 4; i++) begin  m[i] = (m[1] + d); end if (c[2]) begin m[ad + 1'b1] = e; m[ae][5:1] = (m[ae][7:7] ^ m[ad][7:2]); m[0] = d; end else begin case (c[1:0]) 0: begin case (c[1:0]) 0: begin m[0] = m[ad]; m[2] = d; m[2'(m[2])][5:0] = d; end 2: m[1] = d; default: m[ad + 1'b1][5:1] = (c[1] ? m[2] : e); endcase m[1] = d; m[ad][6:5] = d; end 2: m[ae][7:6] = d;  endcase end m[3] = m[ad][5]; m[0] = (c[1] ? m[ad + 1'b1] : e); m[ae] = (m[2][2] + d); m[3] = e;  o = m[ad]; end
endmodule
