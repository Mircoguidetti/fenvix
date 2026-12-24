module b_enum_fsm(input clk, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, input [15:0] g, output reg [31:0] q, output reg [31:0] p); typedef enum logic [1:0] {IDLE, RUN=2'd2, DONE} st; st s, n; logic [3:0] k;
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin s <= IDLE; k <= 0; end else begin s <= n; if (s==RUN) k <= k + 1; else k <= 0; end
always_comb begin n = s; unique case (s) IDLE: if (a) n = RUN; RUN: if (k == c) n = DONE; DONE: n = IDLE; default: n = IDLE; endcase end
always_ff @(posedge clk) begin q <= {s, k}; p <= n; end endmodule
