module ff1(input clk, input [7:0] a, output logic [7:0] y, z); wire dbg = 0; wire on = 1;
 always_ff @(posedge clk iff (dbg && $rose(a[0]))) z <= a;
 always_ff @(posedge clk or posedge on) if (on) y <= 3; else y <= a; endmodule
