module m08(input clk, input [255:0] d, input [4:0] o, output logic [255:0] q); // index with a 5 bit subtraction
always_ff @(posedge clk) for (int i = 0; i < 32; i++) q[8*i+:8] <= d[8*5'(i - o) +: 8]; endmodule
