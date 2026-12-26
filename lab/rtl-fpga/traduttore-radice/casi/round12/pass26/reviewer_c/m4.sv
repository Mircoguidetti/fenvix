module m4(input clk, rst, input [7:0] a, b, output logic [7:0] q, output logic [7:0] r);
logic [7:0] m[4] = '{1,2,3,4}; wire rn = ~(rst | a == 8'h11);
always @(posedge clk or negedge rn) if (!rn) for (int i=0;i<4;i++) m[i] <= 8'(i+1); else m[a[1:0]] <= b + m[b[1:0]];
always_comb begin q = 0; foreach (m[i]) q ^= m[i]; end
always @(posedge rn) r <= m[2];
endmodule
