module e12_fn_const_flag_param(input clk, input [7:0] a, output reg [7:0] q); function automatic [2:0] first(input [7:0] v); logic found; logic [2:0] n; n = 0; if (v[0] && !found) begin n = 1; found = 1; end if (v[1] && !found) begin n = 2; found = 1; end return n; endfunction localparam P = 8'h06; wire [2:0] w = first(P); always @(posedge clk) q <= a + w;
endmodule
