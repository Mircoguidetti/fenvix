//C clk=2,c2=6@1 rst_n

module t(input clk, input c2, input rst_n, input vi, input [3:0] en, input [4:0] di, output [4:0] q2, output [4:0] qo, output [0:0] vo);
logic [4:0] pd1 [0:2]; logic [2:0] pv1;
for (genvar i = 0; i < 3; i++) begin : pp1 if (i == 0) begin always_ff @(posedge clk) begin pd1[0] <= di; pv1[0] <= vi; end end else begin always_ff @(posedge clk) begin if (pv1[i-1]) pd1[i] <= pd1[i-1] ^ 5'(i); pv1[i] <= pv1[i-1]; end end end
wire [4:0] w1 = pd1[2]; wire v1 = pv1[2];
typedef struct packed { logic last; logic [4:0] data; } pl2_t; pl2_t m2 [8]; logic [2:0] wp2, rp2; logic [3:0] c2; wire full2 = c2 == 8; wire push2 = v1 && !full2; wire pop2 = c2 != 0 && en[0]; pl2_t h2;
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin wp2 <= 0; rp2 <= 0; c2 <= 0; end else begin if (push2) wp2 <= wp2 + 1'b1; if (pop2) rp2 <= rp2 + 1'b1; if (push2 != pop2) c2 <= push2 ? c2 + 1'd1 : c2 - 1'd1; end
always_ff @(posedge clk) if (push2) m2[wp2] <= '{last: ^w1, data: w1};
always_comb begin h2 = '0; for (int i = 0; i < 8; i++) if (rp2 == i) h2 = m2[i]; end
wire [4:0] w2 = h2.data ^ {5{h2.last}}; wire v2 = pop2;
typedef struct packed { logic last; logic [4:0] data; } pl3_t; pl3_t m3 [4]; logic [1:0] wp3, rp3; logic [2:0] c3; wire full3 = c3 == 4; wire push3 = v2 && !full3; wire pop3 = c3 != 0 && en[0]; pl3_t h3;
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin wp3 <= 0; rp3 <= 0; c3 <= 0; end else begin if (push3) wp3 <= wp3 == 3 ? '0 : wp3 + 1'b1; if (pop3) rp3 <= rp3 == 3 ? '0 : rp3 + 1'b1; case ({push3, pop3}) 2'b10: c3 <= c3 + 1; 2'b01: c3 <= c3 - 1; default: ; endcase end
always_ff @(posedge clk) if (push3) m3[wp3] <= '{last: ^w2, data: w2};
always_ff @(posedge clk) if (pop3) h3 <= m3[rp3];
wire [4:0] w3 = h3.data ^ {5{h3.last}}; wire v3 = pop3;
assign q2 = w2; assign qo = w3; assign vo = v3;
endmodule
