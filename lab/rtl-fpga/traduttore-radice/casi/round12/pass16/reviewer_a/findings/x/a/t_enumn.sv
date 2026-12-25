typedef enum logic [1:0] {IDLE, RUN, DONE, ERR} st_t;
module sub1(input a, output y); assign y = ~a; endmodule
module bufz(input a, en, output y); assign y = en ? a : 1'bz; endmodule
module t_enumn(input clk, input rst, a, output logic [1:0] o); st_t s, n; always_comb begin n = s; unique case (s) IDLE: if (a) n = RUN; RUN: n = DONE; DONE: n = IDLE; endcase end always_ff @(posedge clk or negedge rst) if (!rst) s <= IDLE; else s <= n; assign o = s; endmodule
