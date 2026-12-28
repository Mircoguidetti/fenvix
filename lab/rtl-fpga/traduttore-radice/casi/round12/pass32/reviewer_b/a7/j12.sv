module j12(input clk, input [3:0] a, output logic [3:0] y, output logic [3:0] g); initial g=9; always_latch if(a[0]) g[1:0]=a[3:2]; assign g[3:2]=2'b10; always_ff @(posedge clk) y<=g; endmodule
