module ff4(input clk, input [7:0] a, output logic [7:0] y, z); wire dbg = 0; wire on = 1; 
 int q[$]; always_ff @(posedge clk) if (dbg) q.push_back(a); assign z = 0;
 always_ff @(posedge clk or posedge on) if (on) y <= 3; else y <= a; endmodule
