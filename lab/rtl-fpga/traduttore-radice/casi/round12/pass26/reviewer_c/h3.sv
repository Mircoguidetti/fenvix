package hp; logic [7:0] g = 3; function automatic void inc(input logic [7:0] x); g = g + x; endfunction endpackage
module h3(input clk, input [7:0] a, b, output logic [7:0] q, r, s);
always_ff @(posedge clk) hp::g <= hp::g + a; assign q = hp::g; always_ff @(negedge clk) r <= hp::g; assign s = 0;
endmodule
