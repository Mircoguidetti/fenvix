typedef enum logic [1:0] {IDLE, RUN, DONE, ERR} st_t;
module sub1(input a, output y); assign y = ~a; endmodule
module bufz(input a, en, output y); assign y = en ? a : 1'bz; endmodule
module t_upd(input clk, input [7:0] d, input [2:0] i, output logic [7:0] o); logic [7:0] m [8]; always_ff @(posedge clk) begin m[i] <= d; m[i+3'd1] <= d+1; end assign o = m[d[2:0]]; endmodule
