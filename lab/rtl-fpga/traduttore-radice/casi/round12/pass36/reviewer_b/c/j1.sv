module j1(input v, input signed [15:0] b, input [3:0] e, output [1:0] x, output [7:0] y, output [15:0] z, output [7:0] w);
assign x = 2'($signed(v)); assign y = 8'(b >> e); assign z = 16'($signed(y)); assign w = 8'($signed(e));
endmodule
