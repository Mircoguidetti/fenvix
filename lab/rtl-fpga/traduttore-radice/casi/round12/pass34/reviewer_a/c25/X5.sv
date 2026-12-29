module t(input clk, input e, input [3:0] a, input [3:0] b, output [3:0] w);
  typedef struct packed {logic [1:0] spare; logic [1:0] v;} s_t; s_t m [0:3]; always_latch if (e) m[a[2:1]].v = b[1:0]; assign w = m[a[2:1]].v;
endmodule
