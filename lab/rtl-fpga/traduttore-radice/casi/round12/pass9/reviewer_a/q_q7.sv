module t(input clk, input rst, input we, input [1:0] a, input [7:0] d, output logic [7:0] o);
typedef struct { logic valid; logic [7:0] data; } entry_t; entry_t q[4];
always_ff @(posedge clk) begin if (rst) begin for (int i=0;i<4;i++) q[i] <= '{valid:1'b0, data:'0}; end else if (we) begin q[a].valid <= 1; q[a].data <= d; end end
assign o = q[a].valid ? q[a].data : 8'hff; endmodule
