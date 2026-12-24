module f05_const_wr(input clk, input [7:0] a, output reg [7:0] q); function automatic integer first(input [7:0] v); logic found; first = 1; if (v[0] && !found) begin first = 2; found = 1; end if (v[1] && !found) begin first = 3; found = 1; end endfunction always @(posedge clk) begin q <= 0; q[first(8'h06)] <= a[0]; end
endmodule
