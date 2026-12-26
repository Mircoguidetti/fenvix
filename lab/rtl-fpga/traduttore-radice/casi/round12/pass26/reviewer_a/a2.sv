module a2(input clk, input [3:0] i, output y, output z);
  localparam int A [2] = '{0, 100};
  assign y = (i + 4'd1) inside {4'd0, A};
  assign z = 4'(i + 4'd1) == 4'd0 || 32'(i) + 1 == 0 || 32'(i) + 1 == 100;
endmodule
