typedef enum logic [1:0] {IDLE, RUN, DONE, ERR} st_t;
module sub1(input a, output y); assign y = ~a; endmodule
module bufz(input a, en, output y); assign y = en ? a : 1'bz; endmodule
module t_loopio(input clk, input [7:0] d, output logic [7:0] o); logic [7:0] sh [4]; always_ff @(posedge clk) begin for (int i = 3; i > 0; i--) sh[i] <= sh[i-1]; sh[0] <= d; end assign o = sh[3]; endmodule
