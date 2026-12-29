module t(input clk, input [3:0] d, input en, output logic [3:0] y); typedef struct {int W; logic en;} cfg; localparam cfg C = '{W: 4, en: 1}; always_ff @(posedge clk) if (en & C.en) y <= d; endmodule
