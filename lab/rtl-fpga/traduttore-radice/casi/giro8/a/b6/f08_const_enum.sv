module f08_const_enum(input clk, input [7:0] a, output reg [7:0] q); function automatic integer first(input [7:0] v); logic found; first = 1; if (v[0] && !found) begin first = 2; found = 1; end if (v[1] && !found) begin first = 3; found = 1; end endfunction enum integer {A = first(8'h06), B} s; always @(posedge clk) begin s <= a[0] ? A : B; q <= s; end
endmodule
