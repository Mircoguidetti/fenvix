// una somma di tre prodotti da 24 bit su un clock, il risultato passa all'altro clock con un segnale che si gira
module mac2ck(input logic clk, clk2, rst_n, v, last, input logic signed [2:0][23:0] a, b, output logic signed [54:0] q, output logic qv, output logic [7:0] n);
  logic signed [54:0] acc, h; logic tg; logic [2:0] sy;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin acc <= '0; h <= '0; tg <= 0; n <= '0; end
    else if (v) begin acc <= (last ? 55'sd0 : acc) + $signed(a[0]) * $signed(b[0]) + $signed(a[1]) * $signed(b[1]) + $signed(a[2]) * $signed(b[2]); if (last) begin h <= acc; tg <= ~tg; n <= n + 8'd1; end end
  always_ff @(posedge clk2 or negedge rst_n) if (!rst_n) begin sy <= '0; q <= '0; qv <= 0; end else begin sy <= {sy[1:0], tg}; qv <= sy[2] ^ sy[1]; if (sy[2] ^ sy[1]) q <= h; end
endmodule
