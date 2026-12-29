module t(input clk, input [7:0] d, output [7:0] a, b, c);
  function automatic int f(input logic signed [3:0] x); case (x) -1: return 3; 4'd15: return 5; 8: return 9; default: return 7; endcase endfunction
  function automatic int g(input logic signed [3:0] x); case (x) -4'sd1: return 3; 15: return 5; default: return 7; endcase endfunction
  function automatic int h(input int x); case (1'b1) x > 3: return 3; x < 0: return 5; default: return 7; endcase endfunction
  localparam int L = f(-1), M = g(-1), N = h(-2); assign a = d + L; assign b = d + M; assign c = d + N;
endmodule
