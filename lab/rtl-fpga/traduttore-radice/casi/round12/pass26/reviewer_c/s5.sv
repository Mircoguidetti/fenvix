module s5(input clk, en, input [7:0] a, output logic [7:0] q, output logic [7:0] r);
logic [7:0] mem[8]; 
always_ff @(posedge clk) if (en) mem[a[2:0]] <= a;
always_ff @(posedge clk) q <= mem[a[5:3]];
always_latch if (en) r = q;
endmodule
