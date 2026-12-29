typedef enum logic signed [2:0] { A = -1, B = 0, C = 2 } e;
module t(input clk, input [7:0] d, output [7:0] a, b);
  function automatic int f(input e x); case (x) A: return 3; B: return 5; default: return 7; endcase endfunction
  localparam int L = f(A), M = f(C); assign a = d + L; assign b = d + M + f(e'(d[2:0]));
endmodule
