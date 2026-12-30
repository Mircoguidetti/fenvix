// true lru as a stack of ways, 16 ways x 32 sets, in one packed vector per set; and a fill order
module t12 #(parameter WY = 16, S = 32) (input logic clk, rst, v, input logic [$clog2(S)-1:0] s, input logic [$clog2(WY)-1:0] w, output logic [$clog2(WY)-1:0] lru); typedef logic [WY-1:0][$clog2(WY)-1:0] st_t; st_t t [S];
  function automatic st_t touch(input st_t x, input logic [$clog2(WY)-1:0] w); logic f; f = 0; touch = x; for (int i = WY - 1; i > 0; i--) begin if (x[i] == w) f = 1; if (f) touch[i] = x[i-1]; end touch[0] = w; for (int i = WY - 1; i > 0; i--) if (x[i] == w) break; else touch[i] = x[i]; endfunction
  always_ff @(posedge clk) if (rst) for (int i = 0; i < S; i++) for (int j = 0; j < WY; j++) t[i][j] <= j; else if (v) t[s] <= touch(t[s], w); assign lru = t[s][WY-1];
endmodule
