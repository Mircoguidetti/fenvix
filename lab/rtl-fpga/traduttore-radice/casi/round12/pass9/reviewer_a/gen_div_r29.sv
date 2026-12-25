module r29(input clk, input rst_n, input [7:0] d, input [3:0] en, input [1:0] s, output logic [1:0] o2, output [28:0] o);
logic [28:0] q;
always_ff @(posedge clk) q[7:0] <= (^q[19]) ? 8'({8{en[0]}}) : q[7:0];
always @(posedge clk) begin if (1'b1) q[15:8] <= 8'(d + 8'(q[28:21])); if (s==2) q[15:8] <= 8'd255; end
always @(posedge clk) begin if (^q[15:8]) q[17:16] <= 2'(~d); if (s==2) q[17:16] <= 2'd3; end
always_ff @(posedge clk or negedge rst_n) if (!rst_n) q[19] <= 1'd1; else if (en[3] & s[0]) q[19] <= 1'({8{en[0]}});
always_ff @(negedge q[19] or negedge rst_n) if (!rst_n) q[28:21] <= 8'd0; else if (en[0]) q[28:21] <= 8'(d);
logic [2:0][1:0][0:0] t;
always @(posedge clk) if (en[0]) t[(s==3?2'd0:s)][0] <= 1'(d >> 0);
always @(posedge clk) if (en[1]) t[(s==3?2'd0:s)][1] <= 1'(d >> 1);
assign o2 = t[s[0]];
assign o = q;
endmodule
