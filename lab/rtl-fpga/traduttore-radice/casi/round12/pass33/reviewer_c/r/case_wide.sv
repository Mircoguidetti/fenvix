module t(input clk, input [7:0] d, output [7:0] a);
  function automatic int f(input logic [99:0] x); case (x) 100'h1_0000_0000_0000_0000_0000: return 3; 0: return 5; default: return 7; endcase endfunction
  localparam int L = f(100'h1 << 80); assign a = d + L;
endmodule
