//C clk=2,c2=6@1 rst_n

module t(input clk, input c2, input rst_n, input vi, input [3:0] en, input [63:0] di, output [63:0] q2, output [63:0] q3, output [63:0] qo, output [0:0] vo);
logic [127:0] ac1; logic [63:0] mc1; logic [6:0] ct1; wire [64:0] ps1 = ac1[127:64] + (ac1[0] ? mc1 : '0);
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin ac1 <= 0; mc1 <= 0; ct1 <= 0; end else begin if (ct1 == 0) begin if (vi) begin ct1 <= 64; ac1 <= {64'(0), di}; mc1 <= di; end end else begin ct1 <= ct1 - 1; ac1 <= {ps1, ac1[63:1]}; end end
wire [63:0] w1 = ac1[63:0]; wire v1 = (ct1 == 1);
typedef struct packed { logic last; logic [63:0] data; } pl2_t; pl2_t m2 [3]; logic [1:0] wp2, rp2; logic [2:0] c2; wire full2 = c2 == 3; wire push2 = v1 && !full2; wire pop2 = c2 != 0 && en[0]; pl2_t h2;
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin wp2 <= 0; rp2 <= 0; c2 <= 0; end else begin if (push2) wp2 <= wp2 == 2 ? '0 : wp2 + 1'b1; if (pop2) rp2 <= rp2 == 2 ? '0 : rp2 + 1'b1; if (push2 != pop2) c2 <= push2 ? c2 + 1'd1 : c2 - 1'd1; end
always_ff @(posedge clk) if (push2) m2[wp2] <= '{last: ^w1, data: w1};
assign h2 = m2[rp2];
wire [63:0] w2 = h2.data ^ {64{h2.last}}; wire v2 = pop2;
typedef struct packed { logic last; logic [63:0] data; } pl3_t; pl3_t m3 [4]; logic [1:0] wp3, rp3; logic [2:0] c3; wire full3 = c3 == 4; wire push3 = v2 && !full3; wire pop3 = c3 != 0 && en[3]; pl3_t h3;
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin wp3 <= 0; rp3 <= 0; c3 <= 0; end else begin if (push3) wp3 <= wp3 == 3 ? '0 : wp3 + 1'b1; if (pop3) rp3 <= rp3 == 3 ? '0 : rp3 + 1'b1; case ({push3, pop3}) 2'b10: c3 <= c3 + 1; 2'b01: c3 <= c3 - 1; default: ; endcase end
always_ff @(posedge clk) if (push3) m3[wp3] <= '{last: ^w2, data: w2};
always_comb begin h3 = '0; for (int i = 0; i < 4; i++) if (rp3 == i) h3 = m3[i]; end
wire [63:0] w3 = h3.data ^ {64{h3.last}}; wire v3 = pop3;
assign q2 = w2; assign q3 = w3; assign qo = w3; assign vo = v3;
endmodule
