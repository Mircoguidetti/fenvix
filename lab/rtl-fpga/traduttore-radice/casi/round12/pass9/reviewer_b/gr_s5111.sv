//C clk=2,c2=6@1 rst_n

module t(input clk, input c2, input rst_n, input vi, input [3:0] en, input [23:0] di, output [23:0] q2, output [23:0] q3, output [23:0] qo, output [0:0] vo);
logic [47:0] ac1; logic [23:0] mc1; logic [6:0] ct1; wire [24:0] ps1 = ac1[47:24] + (ac1[0] ? mc1 : '0);
always_ff @(posedge clk) if (!rst_n) begin ac1 <= 0; mc1 <= 0; ct1 <= 0; end else begin if (ct1 == 0) begin if (vi) begin ct1 <= 24; ac1 <= {24'(0), di}; mc1 <= di; end end else begin ct1 <= ct1 - 1; ac1 <= {ps1, ac1[23:1]}; end end
wire [23:0] w1 = ac1[23:0]; wire v1 = (ct1 == 1);
typedef struct packed { logic last; logic [23:0] data; } pl2_t; pl2_t m2 [3]; logic [1:0] wp2, rp2; logic [2:0] c2; wire full2 = c2 == 3; wire push2 = v1 && !full2; wire pop2 = c2 != 0 && en[0]; pl2_t h2;
always_ff @(posedge clk) if (!rst_n) begin wp2 <= 0; rp2 <= 0; c2 <= 0; end else begin if (push2) wp2 <= wp2 == 2 ? '0 : wp2 + 1'b1; if (pop2) rp2 <= rp2 == 2 ? '0 : rp2 + 1'b1; case ({push2, pop2}) 2'b10: c2 <= c2 + 1; 2'b01: c2 <= c2 - 1; default: ; endcase end
always_ff @(posedge clk) if (push2) m2[wp2] <= '{last: ^w1, data: w1};
always_ff @(posedge clk) if (pop2) h2 <= m2[rp2];
wire [23:0] w2 = h2.data ^ {24{h2.last}}; wire v2 = pop2;
logic le3; always @(clk or v2) if (!clk) le3 <= v2; wire gc3 = clk & le3; logic [23:0] gq3; always_ff @(posedge gc3) gq3 <= w2;
wire [23:0] w3 = gq3; wire v3 = en[0];
assign q2 = w2; assign q3 = w3; assign qo = w3; assign vo = v3;
endmodule
