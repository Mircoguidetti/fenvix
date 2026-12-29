module case_430700567(input clk, input logic signed [16:0] a0, input logic signed [95:0] a1, input logic [129:0] a2, input logic [7:0] a3, output logic [2:0] ov0, output logic signed [95:0] ov1, output logic signed [15:0] ov2);
 task automatic go(output logic [2:0] v0, output logic signed [95:0] v1, output logic signed [15:0] v2);
  v0 = a0;
  v1 = a1;
  v2 = a2;
  if ((((a3 ? a0 : 4'h8) << (1'((v1)))) & (+ v1))) begin
    v1 = (a0[{3'(a0)} +: 9] ~^ 16'haa78);
    v2 ^= 32'($countones(a1));
    v2 = ($signed(32'($countones(8'(v0)))) & (a1 < 9'(a0)));
  end
  {v2, v0} = a0;
  for (int i0 = 0; i0 < 4; i0++) begin
    if (a3) begin
      v2 = a3[7:0];
    end else begin
      v2 = (~ (32'(i0) % (1'((32'sh80000000 || a1)) | 2'sh1)));
      if ((~ (32'h0 ? $unsigned(a3) : {a2, a2}))) begin
        v0[2:2] = 8'hd4;
      end else begin
        v2[7:6] = v2[{3'(a1)} +: 5];
      end
      v1 &= a3;
    end
    case (v1)
      (v2 % (a2 | 2'sh1)): begin
        v0 = (v2[15:10] + (((a0 * a3) != (32'(i0) ? a1 : a1)) >>> (3'((a1)))));
        v0 |= a1;
      end
      (a0 >= a3): begin
        v1 = ($unsigned((a2 & (4'hf >> (5'((a1)))))) inside {2'h1, 4'h0, 16'sh9532});
      end
      default: begin
        v1[70:6] = ((((3'h1 ? a1 : 32'(i0)) - (a1 && v0)) ~^ (~^ 2'h2)) >>> (3'((a1))));
        v1[83:77] = (v1[51:50] * (2'h3 >= v2));
        v2 = (((a2 ? (16'sh0 <<< (4'((32'(i0))))) : ($unsigned(16'h0) inside {8'hff})) ? $signed(a3) : a0[{3'(a2)} +: 2]) | v0);
      end
    endcase
  end
  v2[14:13] = a2[{3'(a3)} +: 9];
  for (int i0 = 0; i0 < 2; i0++) begin
    if ((| a0[10:10])) break;
    v2[10:10] = (^ (~| (32'($countones(a1)) < (v1 <<< (2'((a1)))))));
  end
  case (((a3 ^ a0) ? a2[120:90] : {3'h4, 4'shf, v0}))
    (v1 ~^ a0): begin
      v1 = ((((a3 ? v2 : v0) <<< (5'((v2)))) % (((a1 / (v0 | 2'sh1)) < (v2 ? a3 : a2)) | 2'sh1)) << (6'((v0))));
      v2 *= $signed((v0 - a2));
      v1[83:48] = (- v0);
    end
    (~ a1): begin
      for (int i0 = 0; i0 < 1; i0++) begin
        if ((8'(a2) ? (~| a0) : 32'(i0))) begin
          v1 = a1[76:67];
          v2[2:1] = (a0 - ($unsigned({a3, a3}) >= (v1 + (a3 < v2))));
          v0[1:0] = {a0};
        end else begin
          v2 = ({((v0 & 32'(i0)) & (3'h4 ~^ 8'sh0)), 32'(i0), ($unsigned(a1) inside {1'h1})} ~^ ({(32'(i0) ? 32'(i0) : 32'(i0))} < (~ (^ a3))));
        end
        if (($signed(a3) ^ (a0 ? a0 : 32'(i0)))) continue;
        v0++;
        case (32'(i0))
          v1, (| a2): begin
            {v2, v0} = (v2[7:3] ^ (((a3 ? v2 : v0) & 1'(a2)) + (+ 16'(v2))));
            v2[15:13] = 32'($countones(a0));
          end
          32'(i0): begin
            v2[15:8] = ((($unsigned(a1[94:75]) inside {8'sh1, 1'h1, 4'h8}) >= 16'(4'sh0)) > 3'(32'(i0)));
          end
          default: begin
            v0 = (((~ a0) ~^ 32'($countones((a0 * v1)))) | ((($unsigned(v0) inside {1'h0, 2'sh2}) & a2[111:111]) ^ ({32'hffffffff, v2} % (a2[{3'(v1)} +: 6] | 2'sh1))));
            v0[2:0] = ($unsigned({$signed((32'(i0) | v1)), 16'h1}) inside {4'h4, 3'h4, 4'h1});
          end
        endcase
      end
      if (v2) begin
        v0 = (~ (((v2 >= v2) - (a0 ? a0 : a2)) === (| a3)));
        if (a3[3:0]) begin
          v1++;
          v1[95:90] = (- v0);
          {v1, v0} = ($unsigned((v1[{3'(a0)} +: 5] * a3)) inside {8'shff, 3'sh1});
        end
      end else begin
        v0 = ($unsigned(v0[0:0]) inside {32'shffffffff, 3'sh0, 32'h0});
        v2 = (~ ((($unsigned(a1) inside {16'h543c}) ? $signed(a3) : (3'h7 / (3'h2 | 2'sh1))) ? (- v0) : ($unsigned(a0) inside {32'h1})));
      end
      for (int i0 = 1; i0 >= 0; i0--) begin
        case ((~ (a0 | 32'(i0))))
          v1, (a1 - 4'h0): begin
            v2[5:5] = a0;
            v0[2:2] = v2;
          end
          $signed(v0), a0: begin
            v2[11:3] = a2;
          end
          default: begin
            v1 = v1;
            v0[2:2] = ($unsigned((a1[59:0] % (v2 | 2'sh1))) inside {1'h1, 8'h0, 4'h4});
            v0 = (a3 * (a2[{3'(a3)} +: 7] >>> (3'((8'hff)))));
          end
        endcase
      end
    end
    (v0 ? a3 : 1'sh1): begin
      v2 *= 32'($countones(a2));
      v1 *= ((2'h3 * a0) | {a1, 16'h5b53});
      if ((v1 >= v0)) begin
        v2 = 32'($countones((((v0 ? a1 : a3) <<< (2'((a0)))) / ({(a2 ? v2 : 32'sh80000000)} | 2'sh1))));
        v2++;
        {v1, v0} = (! 32'($countones(((v1 ~^ a1) / ((- v1) | 2'sh1)))));
      end else begin
        v1 = a3[7:5];
        v0 = ($signed({(1'h0 < v1), (~^ v0)}) ~^ v0);
        v0 <<= (v2 ? 32'($countones(v2)) : (1'h1 || 4'h8));
      end
    end
    default: begin
      v1 -= a3;
    end
  endcase
  v0[2:0] = 8'({3{a0}});
 endtask
 logic [2:0] v0; logic signed [95:0] v1; logic signed [15:0] v2;
 always_comb begin go(v0, v1, v2); ov0 = v0; ov1 = v1; ov2 = v2; end
endmodule
