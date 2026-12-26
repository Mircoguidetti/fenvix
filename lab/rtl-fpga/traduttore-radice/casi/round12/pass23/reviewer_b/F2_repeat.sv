module F2(input [1:0] a, output [7:0] y);
  function automatic int f(input logic [1:0] n); f = 0; repeat (n + 2'd1) f = f + 1; endfunction
  localparam int K = f(2'd3);           // 3 + 1 on 2 bits is 0: no round
  assign y = K;
endmodule
