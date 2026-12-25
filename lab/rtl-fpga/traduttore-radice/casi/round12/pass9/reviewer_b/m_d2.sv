module t(input clk, input rst, input rx, output logic [7:0] d, output logic v, output tx, input [7:0] td, input tv, output tr);
  parameter DIV = 5; localparam CW = $clog2(DIV); typedef enum {I, S, D, P} st; st s; logic [CW-1:0] c; logic [2:0] b; logic [1:0] sy; logic [9:0] sh; logic [3:0] n; logic [CW-1:0] tc;
  always_ff @(posedge clk) sy <= {sy[0], rx};
  always_ff @(posedge clk) if (rst) begin s <= I; v <= 0; c <= 0; b <= 0; end else begin v <= 0; case (s) I: if (!sy[1]) begin s <= S; c <= CW'(DIV/2); end S: if (c == 0) begin s <= sy[1] ? I : D; c <= CW'(DIV-1); b <= 0; end else c <= c - 1; D: if (c == 0) begin d <= {sy[1], d[7:1]}; b <= b + 1; c <= CW'(DIV-1); if (&b) s <= P; end else c <= c - 1; P: if (c == 0) begin s <= I; v <= sy[1]; end else c <= c - 1; endcase end
  assign tr = n == 0; assign tx = sh[0] | tr; always_ff @(posedge clk or posedge rst) if (rst) begin n <= 0; sh <= '1; tc <= 0; end else if (tr) begin if (tv) begin sh <= {1'b1, td, 1'b0}; n <= 10; tc <= DIV-1; end end else if (tc == 0) begin tc <= DIV-1; sh <= {1'b1, sh[9:1]}; n <= n - 1; end else tc <= tc - 1;
endmodule
