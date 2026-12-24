module r982000075(input clk, input rst, input [7:0] a, input [7:0] b, input [2:0] i, input e, output [7:0] o0, output [7:0] o1, output [7:0] o2, output logic [7:0] o3, output [7:0] o4);
logic [7:0] v, w, x; logic [7:0] m[4]; logic d, g, l; logic [7:0] y; wire gk;
always_latch if (!clk) l <= e; assign gk = clk & l; always @(posedge clk) d <= a[0];
always @(posedge gk) begin if (b[7]) v = b; if (e) v = (b & (a[2] ? b : a));  end
always @(posedge clk) begin if (i[0]) w[3:0] = (a >> i[1:0]);  o3 <= ({7'd0,d} ^ m[i[1:0]]); end
always @(posedge clk) begin if ((i == 3)) w[7:4] = (e ? {5'd0,i} : b); w[7:4] = b; for (int n = 0, q = i; n < 4; n++) begin if (n == 0 || (a < b)) w[7:4] = ((a[2] ? b : {5'd0,i}) >> i[1:0]); q = q + 1; end  end
always @(posedge clk or posedge rst) begin if (rst) begin  end else begin m[i[1:0]] = a; if (v[1]) m[i[1:0]] = a;  end end
always_comb begin x = a; for (int n=0;n<8;n++) if (a[n]) begin x[n] = ~x[n]; if (b[n]) break; end end
always_latch if (!clk) y = x;
assign o0 = v; assign o1 = w ^ y; assign o2 = m[i[1:0]]; assign o4 = m[0] ^ m[1] ^ m[2] ^ m[3] ^ x;
endmodule

