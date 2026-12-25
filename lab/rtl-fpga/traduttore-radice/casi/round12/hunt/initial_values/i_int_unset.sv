module i_int_unset(input clk, input d, output int q, output logic [3:0] z); int c; always_ff @(posedge clk) begin c <= c + int'(d); z <= {z[2:0], ~^z}; end assign q = c; endmodule
