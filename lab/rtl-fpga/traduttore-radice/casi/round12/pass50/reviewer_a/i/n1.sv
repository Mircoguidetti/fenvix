typedef struct packed {logic v; logic [2:0] tag;} e_t;
module t(input clk, input [1:0] set, input [1:0] way, input we, input [2:0] d, output logic hit, output e_t [3:0][2:0] m);
 always_ff @(posedge clk) if (we && way < 3) begin m[set][way].v <= 1; m[set][way].tag <= d; end
 assign hit = way < 3 ? m[set][way].v : 1'b0;
endmodule
