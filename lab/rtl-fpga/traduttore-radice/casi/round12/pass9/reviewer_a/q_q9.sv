module t(input clk, input [7:0] d, output logic [7:0] o);
typedef struct packed { logic valid; logic [6:0] data; } e_t; e_t p[4]; 
always_ff @(posedge clk) begin p[0] <= d; for (int i=1;i<4;i++) p[i] <= p[i-1]; end assign o = p[3]; endmodule
