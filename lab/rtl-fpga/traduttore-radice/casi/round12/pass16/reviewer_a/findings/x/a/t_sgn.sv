typedef enum logic [1:0] {IDLE, RUN, DONE, ERR} st_t;
module sub1(input a, output y); assign y = ~a; endmodule
module bufz(input a, en, output y); assign y = en ? a : 1'bz; endmodule
module t_sgn(input clk, input signed [7:0] a, input [7:0] b, output logic signed [15:0] o); always_ff @(posedge clk) o <= a * b + (a >>> 2) + $signed(b); endmodule
