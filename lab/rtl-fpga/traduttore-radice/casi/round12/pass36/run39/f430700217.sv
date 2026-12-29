module case_430700217(input clk, input logic [3:0] a0, input logic signed [7:0] a1, input logic signed [95:0] a2, input logic signed [2:0] a3, output logic signed [64:0] ov0, output logic signed [15:0] ov1, output logic signed [95:0] ov2, output logic [62:0] ov3);
 task automatic go(output logic signed [64:0] v0, output logic signed [15:0] v1, output logic signed [95:0] v2, output logic [62:0] v3);
  v0 = a0;
  v1 = a1;
  v2 = a2;
  v3 = a3;
  v3[37:30] = 32'($countones(9'(16'((v2 - a0)))));
  for (int i0 = 2; i0 >= 0; i0--) begin
    v0[52:12] = (~ ((($unsigned(a0) inside {4'h1}) / (a0[1:1] | 2'sh1)) + ((a2 + a1) | v1)));
    for (int i1 = 0; i1 < 3; i1++) begin
      v0[57:11] = $signed(8'h1);
      if ({32'($countones(a1))}) continue;
    end
    v2--;
  end
  v1 *= (v0 == (! v1));
  {v1, v0} = (8'sh80 / ((((4'h7 / (a2 | 2'sh1)) <<< (1'((16'h8000)))) ? a3 : (a1[3:1] % (a1[7:5] | 2'sh1))) | 2'sh1));
  case ((^ v0))
    (16'shffff | 8'sh1): begin
      case ($signed(v1))
        16'h84f0, (a3 >>> (1'((a1)))): begin
          v0 = {{2{v1}}, (v1 * a0)};
        end
        (v3 ? a1 : v1): begin
          v1 = v0[{3'(a1)} +: 5];
          case (v1)
            (a2 ~^ a2), a0[0:0]: begin
              v1[14:14] = v0;
              v3[62:3] = a0;
            end
            (v2 / (1'h0 | 2'sh1)): begin
              v1[11:5] = 4'($signed(((v1 ? v1 : 1'h0) < ($unsigned(v2) inside {8'h1}))));
            end
            ($unsigned(v0) inside {3'h1, 8'hc6}), 1'h0: begin
              {v2, v1} = (a1[5:1] ~^ a2);
              v0[64:14] = (({1{$signed(a1)}} - v0) >= (v3[{3'(a0)} +: 1] === ($unsigned((a3 == 4'shf)) inside {32'h0})));
              v1++;
            end
            default: begin
              v3++;
              v1[10:3] = a3;
            end
          endcase
        end
        default: begin
          if ((a3[2:2] * 32'shffffffff)) begin
            v0[56:20] = 16'(a0);
          end else begin
            v1[14:12] = $signed((v0 ? ((- a0) * (v3 >= 8'sh0)) : v0[49:33]));
          end
          case (4'sh8)
            (a1 >>> (3'((a0)))), v0[48:46]: begin
              v3[58:19] = {(((1'h1 ? a3 : v2) ? 1'(a0) : $unsigned(v3)) - v1), a0, (((| 2'sh0) ? (2'sh0 ? a1 : v1) : (8'hf4 * a2)) & ($unsigned((v2 & a0)) inside {2'h0, 32'sh1}))};
            end
            (v0 ? a3 : v3), v0: begin
              v3++;
            end
            default: begin
              {v2, v1} = a3;
              v3[45:19] = ((v3 && (! (a3 ? v1 : v2))) >>> (2'((32'h1))));
            end
          endcase
          v3 = (v0 >>> (3'((a3))));
        end
      endcase
      v2[84:83] = ({v2, ((v2 * v1) >> (3'((a2)))), 3'($signed(a3))} - (($unsigned(a2) inside {16'h0, 8'h80}) ? 32'($countones((3'sh2 <<< (6'((v0)))))) : 32'h1));
    end
    default: begin
      if (a1) begin
        v2 = 32'($countones(((v3 ? (a1 ? a1 : a3) : (v3 | 3'h5)) | 3'((a1 !== 2'h0)))));
        v3 = ((((32'h0 >>> (2'((a3)))) < (a3 < a1)) + a2) - a0);
      end
      v1[15:15] = (~ {1{($unsigned($signed(v1)) inside {2'sh0, 4'he, 4'sh9})}});
    end
  endcase
  for (int i0 = 0; i0 < 1; i0++) begin
    if ((32'(i0) & (a2 + $signed(16'sh19d6)))) begin
      v3 -= ((a3 ? a0 : a3) * (32'(i0) >= 8'h80));
      v2 = (v3[{3'(v1)} +: 4] & (((v2 % (32'(i0) | 2'sh1)) | (v0 ? v2 : 32'(i0))) ? (32'h1d0251f9 * {2{a2}}) : 3'h4));
    end else begin
      case (((+ a0) & (1'h0 + v1)))
        v3, (a3 ^ 32'(i0)): begin
          v3[28:9] = ({$signed((v1 >>> (3'((3'sh1)))))} << (6'((a2))));
          v2 = {2{(v2[{3'(v1)} +: 4] ~^ ($signed(a3) + v0))}};
          v0 = ({(3'h7 ? 32'($countones(v2)) : {1{32'(i0)}}), ((32'(i0) + v1) ? (a0 ? a3 : a2) : (v2 * v3))} % (1'h1 | 2'sh1));
        end
        default: begin
          v1 = 32'(i0);
        end
      endcase
      v1[11:6] = (a1 + 32'(i0));
      if ((+ a3)) begin
        v3[13:10] = 2'h0;
        v0[49:47] = 32'(i0);
        v3[62:57] = a2[{3'(v2)} +: 6];
      end
    end
    v0 >>= 32'(i0);
    v0 = (($unsigned(($signed(a2) | (v3 ? 32'(i0) : a0))) inside {1'h0, 4'shf, 16'h1}) & ((($unsigned(32'(i0)) inside {8'h0, 32'shffffffff}) | (a3 >>> (3'((v3))))) ? (($unsigned(v3) inside {8'h99, 2'h2, 32'hf77b6bc4}) >>> (6'((a1)))) : ((~ v0) * 3'(32'(i0)))));
    if ($signed((~ v2))) break;
  end
 endtask
 logic signed [64:0] v0; logic signed [15:0] v1; logic signed [95:0] v2; logic [62:0] v3;
 always_comb begin go(v0, v1, v2, v3); ov0 = v0; ov1 = v1; ov2 = v2; ov3 = v3; end
endmodule
