module f12_const_reset(input clk, input rst, input [7:0] a, output reg [7:0] q); function automatic integer first(input [7:0] v); logic found; first = 1; if (v[0] && !found) begin first = 2; found = 1; end if (v[1] && !found) begin first = 3; found = 1; end endfunction always @(posedge clk or posedge rst) if (rst) q <= first(8'h06); else q <= a;
endmodule
