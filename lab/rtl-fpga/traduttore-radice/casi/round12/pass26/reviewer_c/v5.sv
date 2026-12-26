module v5(input clk, input [7:0] a, output logic [7:0] q, output logic [7:0] r);
logic self; always @(posedge clk or posedge self) if (self) self <= 0; else self <= a[0];
always @(posedge self) q <= q + 1; always @(negedge self) r <= r + a;
endmodule
