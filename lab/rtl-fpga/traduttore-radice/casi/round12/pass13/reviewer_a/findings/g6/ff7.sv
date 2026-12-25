module ff7(input clk, input [7:0] a, output logic [7:0] y, z); wire on = 1;
 logic [7:0] m [0:255]; wire dbg = 0; initial if (dbg) $readmemh("x.hex", m); always @(posedge clk) z <= m[a];
 always_ff @(posedge clk or posedge on) if (on) y <= 3; else y <= a; endmodule
