module tg1 #(parameter N = 256)(input clk, rst_n, input [N-1:0] req, input [7:0] thr, output logic [7:0] id, output logic v, output logic [N-1:0] pend);
logic [7:0] pri_ [N]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) for (int i = 0; i < N; i++) pri_[i] <= 0; else pri_[id] <= thr;
always_ff @(posedge clk or negedge rst_n) if (!rst_n) pend <= 0; else begin pend <= pend | req; if (v) pend[id] <= 0; end
logic [7:0] best; always_comb begin best = thr; id = 0; v = 0; for (int i = 0; i < N; i++) if (pend[i] && pri_[i] > best) begin best = pri_[i]; id = 8'(i); v = 1; end end endmodule