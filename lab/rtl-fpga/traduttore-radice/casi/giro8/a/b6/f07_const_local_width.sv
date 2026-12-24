module f07_const_local_width(input clk, input [7:0] a, output reg [7:0] q); function automatic integer first(input [7:0] v); logic found; first = 1; if (v[0] && !found) begin first = 2; found = 1; end if (v[1] && !found) begin first = 3; found = 1; end endfunction always @(posedge clk) begin : b reg [first(8'h06):0] t; t = a; q <= t; end
endmodule
