// a counter of the credits written with = ; another process keeps the largest one seen
module t(input logic clk, rst, inc, dec, input logic [3:0] lim, output logic [3:0] peak, output logic near);
  logic [3:0] cr;
  always_ff @(posedge clk) if (rst) cr = 0; else begin if (inc) cr = cr + 1; if (dec) cr = cr - 1; end
  always_ff @(posedge clk) begin
    logic [3:0] n;
    n = cr > peak ? cr : peak;
    if (rst) n = 0;
    peak <= n; near <= n > lim;
  end
endmodule
