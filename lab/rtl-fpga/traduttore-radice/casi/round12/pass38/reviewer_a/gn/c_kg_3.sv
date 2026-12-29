//C clk=4@1,ck=6@1 rst
module c_kg_3(input clk, ck, rst, en, f, input [3:0] a, b, output [2:0] o_h1, output [0:0] o_r2, output [3:0] o_l3, output [3:0] o_q4, output [2:0] o_d5, output [3:0] o_q6);
wire [2:0] h1; assign h1[0] = clk; for (genvar g = 0; g < 2; g++) begin : h1g logic t = 0; always_ff @(posedge h1[g]) t <= ~t; assign h1[g+1] = t; end
logic [1:0] r2s; always_ff @(posedge clk or posedge rst) if (rst) r2s <= '1; else r2s <= {r2s[0], 1'b0}; wire r2 = r2s[1] | en;
logic [3:0] l3; always_latch if ((ck | en)) l3 = (a + 4'd1);
logic [3:0] q4;
always_ff @(posedge h1[1] iff (a[3]) or posedge r2) if (r2) q4 <= 15; else q4 <= b;
logic d5t = 0; always_ff @(posedge h1[1]) if ((a[3] | a[0])) d5t <= ~d5t; logic [2:0] d5; always_ff @(posedge h1[1]) d5 <= {d5[1:0], d5t}; wire d5p = d5[2] ^ d5[1];
logic [3:0] q6;
always_ff @(negedge ck) q6 <= (b + 4'd1);
assign o_h1 = h1;
assign o_r2 = r2;
assign o_l3 = l3;
assign o_q4 = q4;
assign o_d5 = d5;
assign o_q6 = q6;
endmodule
