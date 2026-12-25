module ff5(input clk, input [7:0] a, output logic [7:0] y, z); wire dbg = 0; wire on = 1; event e; 
 always @(posedge clk) if (dbg) ->e; always @(e) z = a;
 always_ff @(posedge clk or posedge on) if (on) y <= 3; else y <= a; endmodule
