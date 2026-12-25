module stream_wire(input clk, input [12:0] a, input [18:0] b, output [31:0] q, output [12:0] c, output [18:0] d);
  assign q = {<<4{a, b}}; assign {c, d} = {<<3{a, b}};
endmodule
