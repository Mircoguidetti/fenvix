package pk; localparam logic [7:0] I = 8'h5a; typedef enum logic [1:0] {A=2'd2,B=2'd1,C=2'd0} st_t; endpackage
module t import pk::*; (input clk, input rst, input [7:0] x, output logic [7:0] y, output logic o);
logic [7:0] q = I ^ 8'h0f; st_t s = A, s_n;
always_comb begin s_n = s; unique case (s) A: if (x[0]) s_n = B; B: s_n = C; C: s_n = x[1] ? A : C; default: s_n = A; endcase end
always_ff @(posedge clk or negedge rst) if (!rst) s <= A; else s <= s_n;
always_ff @(posedge clk) if (s == B) q <= x;
assign y = q; assign o = s == C;
endmodule
