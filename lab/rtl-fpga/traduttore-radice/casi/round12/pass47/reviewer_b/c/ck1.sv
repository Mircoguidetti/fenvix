// divide by 3 with both edges, ddr in and out, inverted clocks, a clock out of a register file bit, a reset made of a counter, a toggle domain
module ck1(input logic clk, por_n, tm, tck, input logic [1:0] d, input logic [3:0] cfg, output logic [3:0] n3, output logic [1:0] di, output logic qo, output logic [3:0] c0, c1, output logic [2:0] rc, output logic ck3);
  logic [1:0] p; logic a, b; always_ff @(posedge clk or negedge por_n) if (!por_n) begin p <= 0; a <= 0; end else begin p <= p == 2 ? 0 : p + 1; a <= p == 0; end always_ff @(negedge clk or negedge por_n) if (!por_n) b <= 0; else b <= a; assign ck3 = a | b;
  wire ckx = tm ? tck : ck3; always_ff @(posedge ckx or negedge por_n) if (!por_n) n3 <= 0; else n3 <= n3 + 1;
  wire nck = ~clk; logic r0, r1; always_ff @(posedge clk) r0 <= d[0]; always_ff @(posedge nck) r1 <= d[1]; assign di = {r1, r0}; assign qo = clk ? r0 : r1;
  always_ff @(posedge clk or negedge por_n) if (!por_n) rc <= 0; else if (~&rc) rc <= rc + 1; wire rst_i = ~&rc; logic [3:0] rf; always_ff @(posedge clk) if (rst_i) rf <= 0; else rf <= rf ^ cfg;
  always_ff @(posedge rf[1] or posedge rst_i) if (rst_i) c0 <= 0; else c0 <= c0 + 1; always_ff @(posedge rf[2], negedge rf[3]) if (!rf[3]) c1 <= cfg; else c1 <= c1 + c0;
endmodule
