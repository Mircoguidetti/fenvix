module s6(input clk, en, input [7:0] a, output logic [7:0] q, output logic [7:0] r);
logic [7:0] mem[8]; logic l;
always_latch if (en) l = a[0];
always_ff @(posedge clk) if (l) mem[a[2:0]] <= a;
always_ff @(posedge clk) q <= mem[a[5:3]];
assign r = 0;
endmodule
