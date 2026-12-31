// one port, bytes
module t52 #(parameter int D = `ifdef SZ `SZ `else 1024 `endif, B = 4) (input logic clk, input logic we, input logic [$clog2(D)-1:0] a, input logic [B-1:0] be, input logic [8*B-1:0] d, output logic [8*B-1:0] q);
  logic [8*B-1:0] m [D]; always_ff @(posedge clk) begin if (we) for (int b = 0; b < B; b++) if (be[b]) m[a][8*b +: 8] <= d[8*b +: 8]; q <= m[a]; end
endmodule
