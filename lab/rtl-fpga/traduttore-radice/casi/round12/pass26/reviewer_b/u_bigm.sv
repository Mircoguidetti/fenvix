//C clk=2
module bigm(input clk, input we, input [12:0] a, b, input [71:0] d, input [8:0] be, output logic [71:0] q, output logic [71:0] r); logic [71:0] m [5000]; always_ff @(posedge clk) begin for (int i = 0; i < 9; i++) if (we & be[i]) m[a][8*i +: 8] <= d[8*i +: 8]; q <= m[b]; end assign r = m[a]; endmodule
