//C clk=2@0 rn
module c_rb_c_4(input clk, rn, input [15:0] d, input [7:0] a, input [2:0] i, j, input e, f, output [7:0] o0, output [15:0] o1, output [7:0] o2, output [7:0] o3);
logic [15:0] v0;
wire [7:0] w0 = (a[0+:8] + d[1+:8]);
logic [7:0] q0;
logic [7:0] q1;
always @(posedge clk) q1 <= (d[1+:8] - w0[0+:8]);
always @(posedge clk) begin v0[4+:1] = (a[2+:1] ? d[5+:1] : d[5+:1]); v0[4] = d[2+:1]; end
always @(posedge clk) begin v0[0+:4] = (a[4+:4] + d[0+:4]); v0[2+:1] = (a[4+:1] & d[12+:1]); end
always @(posedge clk) case (i[1:0]) 0: v0[5+:9] = d[4+:9]; 1,2: v0[5+:2] = a[4+:2]; default: ; endcase
always @(posedge clk) case (i[1:0]) 0: v0[14+1'(a[4:3])] = d[7+:1]; 1,2: v0[15+:1] = (a[6+:1] ? d[2+:1] : a[5+:1]); default: ; endcase
always @(posedge clk) if (j<3) q0 <= (v0[7+:8] ^ a[0+:8]);
assign o0 = w0;
assign o1 = v0;
assign o2 = q0;
assign o3 = q1;
endmodule
