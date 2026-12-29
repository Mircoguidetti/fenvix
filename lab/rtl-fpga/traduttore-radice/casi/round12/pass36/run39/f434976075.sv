//C clk=2 rst_n
package pk_case_434976075; typedef union packed { logic [5:0] h; logic [1:0][2:0] n; } u_t; typedef struct packed { logic signed [4:0] a; logic [2:0] b; logic c; u_t u; } s_t; typedef enum logic [1:0] {A,B,C,D} e_t; endpackage
module case_434976075 import pk_case_434976075::*; (input clk, input rst_n, input [15:0] x0, input [12:0] x1, input signed [12:0] x2, input [7:0] x3, output [19:0] o0, output [8:0] o1, output [15:0] o2, output [0:0] o3, output [19:0] o4, output [6:0] o5, output [64:0] o6, output [31:0] o7, output [3:0] o8, output [15:0] oe);
 logic signed [4:0][3:0] q0;
 logic [8:0] q1[3];
 logic signed [15:0] q2;
 logic signed [0:0] q3;
 logic signed [4:0][3:0] q4;
 logic signed [6:0] w0;
 logic [64:0] w1;
 logic [31:0] w2;
 logic signed [1:0][1:0] w3;
 always_ff @(posedge clk or negedge rst_n)
  if (!rst_n) begin q2 <= '1; end
  else begin
   q2[4:3] <= ($unsigned(q4[x0[6:5]]) > (q1[0] ^ x3[1:0]));
   q2 <= (w1 ^ $signed(q3));
  end
 assign w2 = ($unsigned((((q4[(x0[13:12] % 5)] <= q4[4]) ? $unsigned(w1) : x1) ~^ x0)) << x0[11:9]);
 always_ff @(posedge clk or negedge rst_n)
  if (!rst_n) begin q1 <= '{default:'0}; end
  else begin
   q1[q2[5:5]] <= ($unsigned(x3) & ($signed(q3) ~^ x1[x3[4:2] +: 4]));
   q1[2] <= ((w2 ^ x3) - (q3 inside {2, [5:13], 6'h1}));
  end
 always_comb begin
   w3 = '0;
   casez (4'((x0[1:1] & (x0[12:1] + x0[5:5]))))
    4'b??01: begin
    w3[x0[0:0]] = ~(!($signed(w2)));
    if ((q1[x1[11:11]] === &(x0[x3[3:1] +: 6]))) begin
     w3[x2[2:2]][w2[10:10]] = ~&((w3 & 11'h7ff));
     w3[x2[12:12]] = x3;
    end
    else begin
     w3 = (14'sh1 ~^ w3[x3[3:3]][x0[7:7]]);
    end
    end
    4'b01?1: begin
    w3 = (x0[15:2] >> (q2[15:13] % 9));
    end
    default: begin
    if (((q4[0] === x0[0:0]) || (q2[(x0[12:10] % 10) +: 7] >= w2))) begin
     w3 = ((q2[6:3] < q2) inside {0, [6:30], 6'd0});
    end
    if ((($signed(x2) + q1[x2[4:4]]) < q0[4])) begin
     w3[w0[4:4]] = ~((q0[(x0[15:14] % 5)] | w1));
    end
    end
   endcase
   w3[0] = (($unsigned(x0) - w2[9:4]) ^ w0);
 end
 always_latch if (clk) w1 = signed'((($signed(q3) ? $signed(q3) : x1) << w0[5:3]));
 always_latch if (!clk) w0 = (!((4'hf ^ 5'd16)) ^ (x0 - (q0[x0[1:0]][x1[12:11]] ^ q3)));
 always_ff @(posedge clk or negedge rst_n)
  if (!rst_n) begin q0 <= '0; end
  else begin
   q0 <= ((w1[55] - x1[(x3[4:2] < 13 ? x3[4:2] : 12)]) >>> 3);
   q0[1] <= ($signed(x3) ? q1[(x2[8:8] < 3 ? x2[8:8] : 2)] : (w1 !== x1[(w2[22:20] < 10 ? w2[22:20] : 9) +: 4]));
  end
 always_ff @(posedge clk) begin
   case (3'((w0[(w0[4:3] < 6 ? w0[4:3] : 5) +: 2] < q4[w0[4:3]][0])))
    3'd1: begin
    if ((4'd12 inside {2, [8:37], 6'h20})) begin
     q3 <= (($signed(q3) ^ w3[0]) | (9'sh100 ^ 17'sh5aa3));
     q3 <= ((w0[w1[52:51] +: 1] & q1[w0[2:2]]) * (x1[5:1] ^ 13'sh6f));
     q4 <= ~|(signed'($signed(q3)));
    end
    if ((x3 <= (w2 ^ x2))) begin
     q4 <= $signed(((w3[x2[3:3]] == x2) ? q2[x2[9:7] +: 6] : x0));
     q3 <= w1;
     q3 <= ((w0 ~^ w0) | 5'h0);
    end
    else begin
     q4[w0[2:1]] <= ((x1[(w0[3:1] < 13 ? w0[3:1] : 12)] inside {0, [4:57], 6'h3}) * x3);
     q4[x2[12:11]][x0[7:6]] <= $signed(q2);
    end
    q4 <= unsigned'((q1[(w2[3:3] < 3 ? w2[3:3] : 2)] <<< x1[8:6]));
    end
    3'd5: begin
    q3 <= x3[2 +: 4];
    end
    3'd6: begin
    q4[2][w0[5:4]] <= ((q4[q2[9:8]] ^ x0[12]) === x2);
    casez (4'((q2[6:3] ? (10'd1 ? 10'd1 : $signed(x0)) : |($signed(q3)))))
     4'b0?11: begin
     q4[x2[4:3]][w0[5:4]] <= (x3[2:2] inside {3, [4:54], 6'sh0});
     q4[(x3[2:1] < 5 ? x3[2:1] : 4)][x1[4:3]] <= (8'sh7e ? (x1[w1[4:2] +: 2] | x1[(x2[8:6] % 9) +: 5]) : (q2[1:1] >> 7));
     q4[(x0[10:9] % 5)][x3[5:4]] <= ~&(w2[10]);
     end
     4'b0?01: begin
     q3 <= (x3[1:0] < (q1[0] ^ x3));
     end
     4'b101?: begin
     q4[3][2] <= (9'h1ff == unsigned'(w0));
     end
     default: begin
     q4[1][1] <= (14'h1 > (w2 >> (x1[11:9] % 9)));
     q3 <= (q2 >> (x1[12:10] % 9));
     end
    endcase
    q4[x2[5:4]] <= ((q4 !== $unsigned(w1)) - 1'h1);
    q3 <= ((!(q4[3][2]) ? x3[1:0] : q2[12]) <<< w0[5:3]);
    end
    default: begin
    casez (3'(((x2 ? q0[x1[1:0]][x0[3:2]] : q0[x3[1:0]]) == (18'h3ffff ^ w1))))
     3'b1?1: begin
     q3 <= (q3 ? q3 : 7'd1);
     end
     3'b0?1: begin
     q4[(w1[13:12] < 5 ? w1[13:12] : 4)][w0[4:3]] <= ((!(x0[3:3]) ? w0 : q3) !== (q0[4] & w3[w1[27:27]]));
     q4[x2[4:3]] <= (q2 ^ (q0[(w0[3:2] < 5 ? w0[3:2] : 4)][q2[15:14]] - q0));
     end
     3'b101: begin
     q3 <= (($signed(w0) ^ w3[w2[10:10]][x2[9:9]]) != q2);
     end
     3'b00?: begin
     q4[(x3[6:5] % 5)] <= ((19'sh7ffff ^ x3) >> (x1[6:4] % 9));
     q4[(x0[14:13] % 5)][x3[5:4]] <= (q4[(q2[13:12] % 5)][0] >>> (w0[3:1] < 9 ? w0[3:1] : 8));
     end
     default: begin
     q4[(w2[8:7] < 5 ? w2[8:7] : 4)] <= ((16'd32768 | 19'd0) - (9'h0 - w2));
     end
    endcase
    q4[w2[31:30]][x2[10:9]] <= ~|((x2[x1[10:8] +: 6] <= q0[x3[5:4]][1]));
    end
   endcase
  end
 assign o0 = q0;
 assign o1 = q1[x1[10:10]];
 assign o2 = q2;
 assign o3 = q3;
 assign o4 = q4;
 assign o5 = w0;
 assign o6 = w1;
 assign o7 = w2;
 assign o8 = w3;
 assign oe = ((((w3 ^ x0[11:6]) ^ (x3 + q2)) + unsigned'((x2 ^ q1[(w0[5:5] % 3)]))) ^ ((7'h1 != x2[12:0]) > ((w2[3] <<< x0[3:1]) & (12'd4095 + w3[w0[1:1]]))));
endmodule
