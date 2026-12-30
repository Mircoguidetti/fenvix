module k12(input clk, input [7:0] d, input [2:0] n, output logic [7:0] q); // chain p[0] = d with registers
logic [7:0] p [5]; assign p[0] = d; for (genvar i = 0; i < 4; i++) always_ff @(posedge clk) p[i+1] <= p[i]; assign q = p[4] ^ p[n % 5]; endmodule
