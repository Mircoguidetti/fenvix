module i_real(input clk, input d, output logic [7:0] s); real r; initial begin r = 1.5; s = 8'(int'(r * 4.0)); end always_ff @(posedge clk) s <= s + d; endmodule
