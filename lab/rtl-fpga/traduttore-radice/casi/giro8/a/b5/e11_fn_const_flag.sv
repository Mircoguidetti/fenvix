module e11_fn_const_flag(input clk, input [7:0] a, output reg [7:0] q); function automatic [2:0] first(input [7:0] v); logic found; logic [2:0] n; n = 0; if (v[0] && !found) begin n = 1; found = 1; end if (v[1] && !found) begin n = 2; found = 1; end if (v[2] && !found) begin n = 3; found = 1; end return n; endfunction always @(posedge clk) q <= a + first(8'h06);
endmodule
