module r269(input clk, input rst_n, input [7:0] d, input [3:0] en, input [1:0] s, input clk2, output [10:0] o, output logic [7:0] o3);
logic [10:0] q;
always @(posedge clk) if (en[3]) q[7:0] <= 8'(d);
always @(posedge clk) for (int k=0;k<2;k++) if (1'b1 | d[k]) q[8+k] <= d[k];
always_ff @(posedge clk) q[10] <= (en[3] & s[0]) ? 1'(8'(q[9:8])) : q[10];
assign o = q;
always_ff @(posedge clk) o3 <= 8'(q) + o3;
endmodule
