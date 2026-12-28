module j11(input clk, input [3:0] a, output logic [3:0] y); logic [3:0] g=9; always_latch if(a[0]) g=a; always_ff @(posedge clk) y<=g; endmodule
