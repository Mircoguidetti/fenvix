typedef enum logic [1:0] {IDLE, RUN, DONE, ERR} st_t;
module sub1(input a, output y); assign y = ~a; endmodule
module bufz(input a, en, output y); assign y = en ? a : 1'bz; endmodule
module t_past1(input clk, input [2:0] i, input [7:0] d, output logic [7:0] o); logic [7:0] m [6]; always_ff @(posedge clk) if (i < 6) m[i] <= d; assign o = m[i]; endmodule
