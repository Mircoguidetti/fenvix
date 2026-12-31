typedef struct packed {logic v; logic [2:0] tag;} e_t;
module t(input clk, input [1:0] set, input [1:0] way, input we, input [3:0] d, output logic [3:0] hit, output e_t [3:0][2:0] m);
 always_ff @(posedge clk) if (we && way < 3) m[set][way] <= d;
 assign hit = way < 3 ? m[set][way] : '0;
endmodule
