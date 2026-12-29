//C clk=2 rst_n
package pk_case_404976291; typedef union packed { logic [5:0] h; logic [1:0][2:0] n; } u_t; typedef struct packed { logic signed [4:0] a; logic [2:0] b; logic c; u_t u; } s_t; typedef enum logic [1:0] {A,B,C,D} e_t; endpackage
module case_404976291 import pk_case_404976291::*; (input clk, input rst_n, input signed [63:0] x0, input [0:0] x1, input [31:0] x2, output [32:0] o0, output [1:0] o1, output [14:0] o2, output [1:0] o3, output [15:0] oe);
 logic [32:0] q0;
 logic [1:0] q1;
 logic signed [2:0][4:0] q2;
 logic [1:0] w0;
 function automatic signed [17:0] f0(input [3:0] a, input signed [6:0] b); logic [17:0] t; t = 18'(a);
  case (3'((t[1] & (17'sh0 ^ $unsigned(a)))))
   3'd7: begin
   t[10:1] = ((t ^ 2'h0) ^ ~|(t));
   end
   3'd6: begin
   if (a) begin
    t ^= (($signed(a) + t[t[6:3]]) inside {0, [4:21], 6'h27});
   end
   else begin
    t = ((a[t[11:10]] + t[9:6]) ^ ~(t));
    t = (t[9 +: 3] ? b[(a[3:2] < 7 ? a[3:2] : 6)] : b[4:1]);
   end
   case (3'($unsigned($signed(b))))
    3'd3: begin
    t = ((t ~^ b[5:5]) | (20'h80000 << b[4:2]));
    t = 20'sh0;
    t[8:8] = ((b[0:0] <= $signed(a)) ? (a ^ b[6:1]) : (t ? a[a[1:0]] : b));
    end
    3'd2: begin
    t = b[6:3];
    t = ((a ? b[1:0] : t[1:0]) ^ ~|(t[16:2]));
    t[10:6] = (a[t[3:2]] inside {3, [6:46], 6'h0});
    end
    3'd1: begin
    t[12:11] = ($signed(a) | ($signed(t) < t));
    end
    3'd5: begin
    t = (($unsigned(b) < t[6:4]) ? a : (a[0:0] inside {2, [7:30], 6'd1}));
    t &= (b == ($signed(a) ~^ 1'sh0));
    end
    default: begin
    t = (a[3:0] <<< (b[4:2] < 9 ? b[4:2] : 8));
    end
   endcase
   if (($signed(t) - b[b[4:3] +: 1])) begin
    t = (((a[a[3:2]] == b) ? 11'd1662 : t[t[13:10] +: 3]) >> a[2:0]);
   end
   else begin
    t = ((8'shff ^ $unsigned(a)) ^ $signed(b));
   end
   end
   3'd5: begin
   t -= ((b - a[1]) >> a[2:0]);
   if (((5'h1f * t[b[3:0]]) < a[2:0])) begin
    t[15:1] = ((20'd1048575 ^ b[3:2]) | ($unsigned(a) === $signed(t)));
   end
   end
   default: begin
   t = ((a[b[3:2]] ^ $signed(a)) ^ (a[1:1] ^ a));
   end
  endcase
  if (!((t * b))) begin
   case (4'((($signed(a) * b[1:1]) + (b[3:0] | t[15:1]))))
    4'd15: begin
    t |= ($signed(a) !== $signed(b));
    end
    4'd1: begin
    t = ((b * t) ^ (t[t[17:14]] ? b[5:5] : t));
    t = b[t[4:3] +: 2];
    t -= ((t[9:7] - t) + (a ~^ a[3:2]));
    end
    4'd4: begin
    t[a[3:0]] = (b[5:3] ^ (b === a));
    t[1:1] |= (^(t) ~^ (b - a));
    end
    4'd11: begin
    t = ((t[7:6] !== 20'shfffff) < $signed(t));
    end
    default: begin
    t += (((a <= t[17:7]) || (t != t[6:1])) ? (b[(a[1:0] % 7)] ~^ t) : $signed(t));
    end
   endcase
   for (int i0=0;i0<3;i0++) begin
    t = i0[0];
    t[(b[3:0] % 18)] = ($signed(i0) + $signed(a));
   end
   t = (b[2 +: 2] inside {3, [8:53], 6'd1});
  end
  else begin
   case (2'(b))
    2'd3: begin
    t = (a >> t[9:7]);
    t = (($signed(a) ^ a) >= (2'h2 | b[t[5:4] +: 2]));
    end
    2'd2: begin
    t = (b[(a[3:2] < 7 ? a[3:2] : 6)] + (a <<< (a[3:1] < 9 ? a[3:1] : 8)));
    end
    2'd0: begin
    t[14:3] = |((15'h1 ^ t));
    t |= (!($signed(b)) << (a[2:0] < 9 ? a[2:0] : 8));
    t[0 +: 4] = ((t[14:1] !== a[3:2]) ^ signed'(a));
    end
    default: begin
    t[0 +: 2] = (b[3] ~^ ((a != t[16:7]) ? b[4:1] : $unsigned(t)));
    t[b[4:1]] ^= ((t >> (a[3:1] % 9)) inside {0, [7:39], 6'h20});
    t ^= ((b >> t[4:2]) inside {2, [7:54], 6'h3f});
    end
   endcase
   if (($signed(b) === $unsigned(t))) begin
    t[(b[4:1] < 18 ? b[4:1] : 17)] += (($signed(t) ^ a[2:1]) inside {0, [6:28], 6'h1b});
    t = ((a !== 16'd1) != b);
   end
   else begin
    t = ((a << 2) & t[9:2]);
    t = ((($signed(a) === b[1:0]) ? $signed(b) : b[5]) < (t ^ b[0:0]));
   end
  end
  if ((t[8:8] < (19'sh40000 ~^ t[a[3:0]]))) begin
   t[11:0] &= (((b <= $signed(t)) ? 18'd262143 : t) ~^ (a[3:1] - b[t[7:6] +: 1]));
  end
  else begin
   t = (19'h0 ^ ($signed(b) | a[a[3:2]]));
  end
  return t;
 endfunction
 always_ff @(posedge clk or negedge rst_n)
  if (!rst_n) begin q2 <= '1; end
  else begin
   for (int i0=0;i0<2;i0++) begin
    if (((10'sh3ff ^ $unsigned(i0)) === (8'd0 + 20'sh80000))) begin
     q2[x2[17:17]] <= ((i0[0:0] * i0) != q2);
     q2 <= (($signed(x1) ^ 20'd654407) ~^ (i0[q0[27:27]] - i0));
     q2[1] <= &((12'h800 == w0));
    end
    if (($signed(i0) == w0)) begin
     q2 <= ~(((7'sh1 <= x1) ? $signed(x2) : q2[(x0[61:61] < 3 ? x0[61:61] : 2)][q0[14:13]]));
     q2 <= ((1'd0 & 4'd0) <<< x0[52:50]);
     q2[1][(x0[13:12] < 5 ? x0[13:12] : 4)] <= (((x1 <= i0[2:1]) ? $signed(x1) : i0[1:0]) >> 5);
    end
    else begin
     q2[(q0[21:21] < 3 ? q0[21:21] : 2)][(w0[1:0] < 5 ? w0[1:0] : 4)] <= (q2 != (i0 * q1[q0[15:15]]));
    end
    q2 <= (f0(x0,4'sh0) < (i0 | q2[(x0[25:25] < 3 ? x0[25:25] : 2)]));
   end
  end
 always_comb begin
   w0 = '0;
   w0[w0[1:1]] = (($signed(q1) <= $signed(q1)) ? f0($unsigned(q0),x2[10:1]) : x2[(q1[1:0] < 32 ? q1[1:0] : 31)]);
   w0 = ((q2[w0[1:1]][w0[1:0]] ^ q0[w0[1:0] +: 15]) >= $signed(x1));
 end
 always_ff @(posedge clk) if (((8'd1 !== x2[6:0]) < f0(x0[18:2],$signed(x2)))) begin
   casez (3'((w0 ~^ (x1 & q0))))
    3'b?01: begin
    q0[q0[23:19]] <= unsigned'((12'h800 ^ q0[22:2]));
    q0 <= f0((8'd20 < $unsigned(x0)),x0);
    end
    3'b?0?: begin
    q0 <= (f0(x2[30:11],q2[q1[0:0]][(x2[11:10] < 5 ? x2[11:10] : 4)]) inside {0, [6:37], 6'd1});
    end
    3'b?01: begin
    case (4'(((w0 ? q1[x0[21:21]] : w0[x0[38:38]]) ^ (w0 >> q1[1:0]))))
     4'd7: begin
     q0[x0[35:31]] <= x2;
     q0 <= ((x1 ^ q1[0]) === ~&(q2[0][x0[61:60]]));
     end
     4'd2: begin
     q0 <= $signed(w0);
     end
     4'd8: begin
     q0 <= unsigned'((q0[x0[13:9]] | q1[x2[1:1]]));
     q0 <= ((4'd15 <= w0) inside {3, [7:55], 6'd1});
     q0[w0[1:0] +: 13] <= ((x0[56:2] | q2[q0[12:12]][(q0[19:18] % 5)]) < ~^($signed(x1)));
     end
     default: begin
     q0[(w0[1:0] < 25 ? w0[1:0] : 24) +: 9] <= $unsigned(x2);
     end
    endcase
    q0 <= ((x1 == w0[q1[1:1]]) * (q0[9:8] ~^ q2[0]));
    end
    3'b?11: begin
    for (int i2=0;i2<3;i2++) begin
     q0 <= ($signed(i2) < (q1 <<< (x0[30:28] % 9)));
     q0 <= !(w0[x0[27:27]]);
     q0 <= ((i2 + q0) << (q0[3:1] < 9 ? q0[3:1] : 8));
    end
    if ((x1 * $signed(x1))) begin
     q0[10 +: 13] <= ((q1 ? 10'sh3ff : x2) < (q2[q0[0:0]][2] - w0));
    end
    else begin
     q0 <= q1[1];
    end
    for (int i3=0;i3<2;i3++) begin
     q0[7:7] <= (f0(16'd1,i3[0:0]) !== x2[(x2[10:7] % 29) +: 4]);
    end
    end
    default: begin
    case (3'($signed((w0 ^ q2[(x0[46:46] % 3)]))))
     3'd0: begin
     q0 <= (q0[(q0[26:22] < 33 ? q0[26:22] : 32)] ? w0[q0[12:12]] : (x2 + $unsigned(w0)));
     q0[27:17] <= (f0($signed(x1),w0[x2[10:10]]) ~^ (4'shf - w0));
     q0 <= (f0(x1,x2) == (x0 > $signed(x1)));
     end
     3'd7: begin
     q0 <= ($signed(x0) ~^ q2[x0[24:24]][(q0[12:11] < 5 ? q0[12:11] : 4)]);
     end
     3'd3: begin
     q0 <= ((x2 ^ x2) inside {1, [9:15], 6'h1});
     end
     default: begin
     q0[5:3] <= q2[(q0[27:27] < 3 ? q0[27:27] : 2)][q0[6:5]];
     end
    endcase
    end
   endcase
  end
 always_ff @(posedge clk or negedge rst_n)
  if (!rst_n) begin q1 <= 8'd0; end
  else if (((q2[q0[22:22]][q1[1:0]] != q0[24:15]) && q1)) begin
   case (3'((((1'sh1 <= x2[23:12]) ? q2 : x1) ^ x2[x0[29:26] +: 7])))
    3'd1: begin
    casez (2'((x0 ? (x0[49:37] | q1[0]) : w0[x0[2:2]])))
     2'b?1: begin
     q1 <= $signed((q1 * $unsigned(q0)));
     q1[x2[6:6]] <= ((12'sh0 !== 8'h0) ? (x2 ^ $signed(w0)) : (q0 ^ q2[(w0[0:0] < 3 ? w0[0:0] : 2)][4]));
     q1 <= (($unsigned(x2) ^ 15'h59e9) >> 1);
     end
     2'b1?: begin
     q1 <= ((q0[q1[1:0] +: 5] ^ q2) inside {1, [6:27], 6'sh0});
     q1[q0[31:31]] <= ((6'sh3f <= x0) * (q0 ~^ q1));
     q1 <= ((q2[(w0[0:0] < 3 ? w0[0:0] : 2)][1] ? $signed(x1) : q1[w0[1:1]]) >> q0[19:17]);
     end
     2'b11: begin
     q1 <= ((x2[q0[25:21]] & x0) >>> x0[34:32]);
     q1 <= q1;
     q1 <= ((x0[56:37] !== q0) ? ($signed(x2) | x0[(q0[20:16] < 53 ? q0[20:16] : 52) +: 12]) : (q0[1:0] ^ $signed(q1)));
     end
     default: begin
     q1[x2[19:19]] <= (($signed(x0) >>> x0[41:39]) === ~^(x0[49:48]));
     q1 <= x0;
     q1 <= ((x1 ^ 12'sh1) + q2[x0[30:30]]);
     end
    endcase
    end
    3'd6: begin
    q1 <= ((x1 | w0[1]) ^ (w0 - x2[27:27]));
    casez (2'((($signed(q1) + q1) ^ (q2[(x0[39:39] % 3)] ^ w0[q0[24:24]]))))
     2'b??: begin
     q1[x0[22:22]] <= (x2[0:0] * (q0[7:1] inside {1, [4:41], 6'd63}));
     q1 <= f0(f0($signed(x1),q1[w0[0:0]]),x0[q0[28:24] +: 20]);
     end
     2'b??: begin
     q1 <= (q2[q0[22:22]] ? ($unsigned(x0) <<< w0[1:0]) : $unsigned(q0));
     end
     default: begin
     q1[q0[11:11]] <= (((q1[0] == $signed(x1)) ? q2 : q2[w0[1:1]][(x0[28:27] % 5)]) >>> x0[24:22]);
     end
    endcase
    end
    3'd2: begin
    casez (2'((((x0[6:1] != $signed(x0)) ? q0[8 +: 12] : q2) ~^ (!(q2[q1[0:0]][(q0[8:7] < 5 ? q0[8:7] : 4)]) ? $unsigned(q0) : 9'shcc))))
     2'b01: begin
     q1[x0[53:53]] <= (x2 | (x1 >= q1[x2[5:5]]));
     end
     2'b01: begin
     q1[q0[16:16]] <= ((q1[w0[0:0]] === x0[(q1[1:0] < 44 ? q1[1:0] : 43) +: 21]) * (x0[q0[14:9]] >>> (q1[1:0] % 9)));
     q1[w0[0:0]] <= ((q0 | q2[(x2[20:20] < 3 ? x2[20:20] : 2)][(q0[5:4] < 5 ? q0[5:4] : 4)]) inside {2, [9:53], 6'h3f});
     q1 <= ((x2[12:6] + $signed(x0)) * (x0 ^ x0));
     end
     2'b?0: begin
     q1 <= (f0(q0[31:31],w0) ^ (q2[(w0[0:0] < 3 ? w0[0:0] : 2)] ? 20'sh80000 : $signed(x0)));
     end
     default: begin
     q1 <= (|(q2) | q2);
     q1 <= ((x0 inside {0, [7:18], 6'h0}) !== (12'sh800 ^ q0));
     end
    endcase
    for (int i1=0;i1<2;i1++) begin
     q1 <= (($unsigned(x0) === x0[32:15]) & (18'd42368 === w0));
     q1[0] <= (unsigned'($signed(i1)) <<< x2[18:16]);
    end
    end
    3'd5: begin
    q1 <= x2;
    q1[x2[24:24]] <= (x2[q0[5:1]] & w0);
    end
    default: begin
    q1 <= f0((q2[0] & q1[q1[0:0]]),($signed(x1) + q1[1]));
    q1 <= (q2[w0[1:1]] * q0);
    end
   endcase
   if ((w0 + $signed(x2))) begin
    if (((x0[44:24] != x0[q1[1:0]]) === ^(x0[x0[41:36]]))) begin
     q1 <= ($unsigned($signed(w0)) > (q0[0:0] - $signed(x1)));
    end
    else begin
     q1 <= ((q2[w0[0:0]] * x0[w0[1:0] +: 17]) >> q0[19:17]);
     q1 <= ((7'd0 === q0[(q0[17:14] % 24) +: 10]) << (x2[23:21] < 9 ? x2[23:21] : 8));
     q1 <= ^(q2[q1[1:1]][w0[1:0]]);
    end
   end
   q1 <= ((x0 + x0) != (x1 & q0[15:0]));
  end
 assign o0 = q0;
 assign o1 = q1;
 assign o2 = q2;
 assign o3 = w0;
 assign oe = (!((!(x2[23]) < $signed(q1))) ? (f0(q1,(q0[22:21] inside {1, [9:22], 6'sh0})) + ((x2 < x2[(x2[25:22] % 28) +: 5]) ? (q1[x0[25:25]] <<< x0[22:20]) : unsigned'(w0[1]))) : (((q2[x0[5:5]][w0[1:0]] ^ $signed(q0)) > (q0 ^ x2)) & ($signed($unsigned(q1)) - (q0 ^ q1[1]))));
endmodule
