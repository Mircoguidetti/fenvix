module v7(input clk, en, input [7:0] a, output logic [7:0] q, output logic [7:0] r);
logic p, s; always @(posedge clk) p <= a[0]; always @(posedge en) s <= p; 
always @(posedge clk or posedge s) if (s) q <= 0; else q <= q + 1;
always @(posedge en or negedge p) if (!p) r <= 7; else r <= q;
endmodule
