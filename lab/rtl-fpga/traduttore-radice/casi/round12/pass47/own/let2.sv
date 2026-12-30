class sat; static function logic [7:0] of(input logic [7:0] x); return x; endfunction endclass
module let2(input logic clk, input logic [7:0] a, output logic [7:0] y);
  assign y = x; logic [7:0] x; assign x = sat::of(a);
endmodule
