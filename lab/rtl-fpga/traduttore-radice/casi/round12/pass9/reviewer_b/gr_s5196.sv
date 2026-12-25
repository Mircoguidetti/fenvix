//C clk=2,c2=6@1 rst_n

module t(input clk, input c2, input rst_n, input vi, input [3:0] en, input [15:0] di, output [15:0] q3, output [15:0] q4, output [15:0] qo, output [0:0] vo);
typedef enum logic [4:0] { IDLE1 = 5'd1, LOAD1 = 5'd2, RUN1 = 5'd4, DONE1 = 5'd8, ERR1 = 5'd16 } st1_t; st1_t s1, ns1; logic [3:0] t1; logic [15:0] a1; logic bz1;
always_comb begin ns1 = s1; bz1 = 1'b1; case (s1) IDLE1: begin bz1 = 1'b0; if (en[0]) ns1 = RUN1; end LOAD1: begin if (en[1]) ns1 = LOAD1; end RUN1: begin if (t1 == 10) ns1 = RUN1; else if (t1[2]) ns1 = IDLE1; end DONE1: begin if (en[3]) ns1 = LOAD1; else if (t1[3]) ns1 = IDLE1; end ERR1: begin if (en[0]) ns1 = IDLE1; else if (t1[0]) ns1 = DONE1; end default: ns1 = IDLE1; endcase end
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin s1 <= IDLE1; t1 <= 0; a1 <= 0; end else begin s1 <= ns1; t1 <= s1 != ns1 ? '0 : t1 + 1'b1; if (s1 == LOAD1) a1 <= di; else if (s1 inside {RUN1, ERR1}) a1 <= {a1[14:0], ^a1}; end
wire [15:0] w1 = a1; wire v1 = !bz1;
typedef struct packed { logic last; logic [15:0] data; } pl2_t; pl2_t m2 [5]; logic [2:0] wp2, rp2; logic [3:0] c2; wire full2 = c2 == 5; wire push2 = v1 && !full2; wire pop2 = c2 != 0 && en[2]; pl2_t h2;
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin wp2 <= 0; rp2 <= 0; c2 <= 0; end else begin if (push2) wp2 <= wp2 == 4 ? '0 : wp2 + 1'b1; if (pop2) rp2 <= rp2 == 4 ? '0 : rp2 + 1'b1; case ({push2, pop2}) 2'b10: c2 <= c2 + 1; 2'b01: c2 <= c2 - 1; default: ; endcase end
always_ff @(posedge clk) if (push2) m2[wp2] <= '{last: ^w1, data: w1};
assign h2 = m2[rp2];
wire [15:0] w2 = h2.data ^ {16{h2.last}}; wire v2 = pop2;
logic tg3, tq3; logic [2:0] sy3; logic [15:0] hd3, dd3; logic pu3;
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin tg3 <= 0; hd3 <= 0; end else begin if (v2) begin tg3 <= ~tg3; hd3 <= w2; end end
always_ff @(posedge c2 or negedge rst_n) if (!rst_n) begin sy3 <= 0; dd3 <= 0; end else begin sy3 <= {sy3[1:0], tg3}; if (sy3[2] ^ sy3[1]) dd3 <= hd3; end
always_ff @(posedge clk) {pu3, tq3} <= {tq3, sy3[2]};
wire [15:0] w3 = dd3; wire v3 = (pu3 ^ tq3);
typedef struct packed { logic last; logic [15:0] data; } pl4_t; pl4_t m4 [8]; logic [2:0] wp4, rp4; logic [3:0] c4; wire full4 = c4 == 8; wire push4 = v3 && !full4; wire pop4 = c4 != 0 && en[0]; pl4_t h4;
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin wp4 <= 0; rp4 <= 0; c4 <= 0; end else begin if (push4) wp4 <= wp4 + 1'b1; if (pop4) rp4 <= rp4 + 1'b1; case ({push4, pop4}) 2'b10: c4 <= c4 + 1; 2'b01: c4 <= c4 - 1; default: ; endcase end
always_ff @(posedge clk) if (push4) m4[wp4] <= '{last: ^w3, data: w3};
always_ff @(posedge clk) if (pop4) h4 <= m4[rp4];
wire [15:0] w4 = h4.data ^ {16{h4.last}}; wire v4 = pop4;
assign q3 = w3; assign q4 = w4; assign qo = w4; assign vo = v4;
endmodule
