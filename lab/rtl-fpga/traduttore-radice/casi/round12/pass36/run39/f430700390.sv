module case_430700390(input clk, input logic [1:0] a0, input logic [0:0] a1, input logic signed [3:0] a2, input logic [16:0] a3, output logic [0:0] ov0, output logic [16:0] ov1, output logic signed [64:0] ov2);
 logic [0:0] v0; logic [16:0] v1; logic signed [64:0] v2;
 always_comb begin
  v0 = a0;
  v1 = a1;
  v2 = a2;
  v1 = a3;
  v1[9:6] = v2[{3'(v1)} +: 1];
  v1[12:12] = 9'(($unsigned(16'h619c) inside {3'h0, 2'h0, 8'h8e}));
  case ((~^ v0))
    v2: begin
      v1[14:3] = v0[0:0];
    end
    default: begin
      v0[0:0] = 32'($countones(a2));
      v2 = 3'h7;
      if (((($unsigned(a1) inside {32'shffffffff, 4'h1, 3'h1}) < (a1 >>> (2'((v0))))) * 32'($countones(a2[2:0])))) begin
        v0[0:0] = ((((8'h1 >>> (1'((v2)))) ^ (a3 + v1)) < (- (a2 >>> (1'((v1)))))) % ((a0[1:0] * v2) | 2'sh1));
      end else begin
        if ((($unsigned(16'sh8000) >>> (2'((v0)))) === ($unsigned(1'sh1) inside {16'h8000, 16'sh8000, 1'h0}))) begin
          v1 = ((32'h1 ~^ {2{(v2 ? v0 : 8'h1)}}) * 1'h1);
        end
        case ((v2 === a0))
          $signed(4'h8): begin
            v1 = $signed((~ ((a3 > a0) + {a0, 4'h9, a1})));
          end
          (~ 32'sh80000000): begin
            v2 = (- {3{$unsigned(v1)}});
            v1[16:14] = a1;
            v2 += v2;
          end
          v0: begin
            v2 = a0;
            v0 -= ($unsigned({a0}) inside {8'sh1, 32'h1});
            v1 = {1{($unsigned(a3[{3'(a3)} +: 6]) inside {8'h1, 1'h1, 3'h4})}};
          end
          default: begin
            v0[0:0] = ((($unsigned((v1 ~^ v0)) inside {4'h0}) % (((a3 ? a2 : v2) && (a1 >>> (2'((a0))))) | 2'sh1)) ? a1 : ((a0 ? a0 : 3'h5) && (v2 >>> (3'((1'h1))))));
            v0 = {1{(32'h945276c ? ((a3 > v2) >>> (1'((v0)))) : (^ v2))}};
            v2[61:60] = (((v0 ^ (v1 ~^ v0)) < $unsigned($signed(a0))) ? (8'(v2[{3'(v2)} +: 7]) >>> (3'((v1)))) : (((a0 + a0) >= v0) / (a0 | 2'sh1)));
          end
        endcase
        v2[64:61] = $signed($signed(((a1 && v1) && 8'sh0)));
      end
    end
  endcase
  case ({1{(4'sh1 || v1)}})
    2'h0, v2: begin
      v0 = (((a3 ^ {v0, v0, 8'h80}) >>> (2'((16'h1)))) >>> (3'((v2))));
      for (int i0 = 0; i0 < 4; i0++) begin
        if (32'(i0)) begin
          v2--;
          v1 = v1;
          v0[0:0] = (v0 + 3'(32'shffffffff));
        end else begin
          v1[16:15] = (+ v1);
          v2 -= ($unsigned(a3) inside {8'h0, 2'h0});
        end
      end
    end
    default: begin
      if ({2{((a3 && 2'sh3) / (32'h80000000 | 2'sh1))}}) begin
        v2 = {2{$signed(((v2 | a3) + {a0, a0, 16'h8000}))}};
        v2 = a2;
      end else begin
        v2[37:25] = (- (& (- (a2 < v0))));
        {v2, v0} = ((v1 <<< (1'((v2)))) >= ({(a3 ? v2 : v0), ($unsigned(a0) inside {8'h0}), (8'sh1 || v2)} | a2[1:1]));
      end
      if (v0) begin
        v1 = $signed(a1);
        v0[0:0] = (~ a0[1:0]);
        v0[0:0] = (a3 & ({2{a0[1:0]}} || a3[{3'(a1)} +: 1]));
      end else begin
        v1[16:16] = ({3{32'($countones((a0 % (v0 | 2'sh1))))}} * ((16'h3a8f || (a1 ? a3 : a1)) <= (a3 & (8'h80 ~^ a0))));
        v2 = (a3 > ((a2[2:0] >>> (1'((a0)))) >>> (3'((a0)))));
      end
    end
  endcase
  v2 = {($unsigned(($unsigned((v2 | v1)) inside {4'h8, 8'h2c, 8'h0})) inside {4'h0, 4'h1, 2'h3}), a0};
  for (int i0 = 1; i0 >= 0; i0--) begin
    if (a0) continue;
    if (a0) begin
      v0[0:0] = (1'h1 | 4'hf);
      v2[51:50] = ((($unsigned(v0[0:0]) inside {4'h5}) % ($signed((3'sh1 ? v0 : a0)) | 2'sh1)) - 8'(((a0 ? 32'(i0) : 32'(i0)) >= (a3 == a0))));
      v0[0:0] = (((a0[1:1] & (a0 ^ a0)) === ((32'(i0) ? v0 : 8'h80) >>> (1'((v1))))) ^ $signed(((v0 ^ 32'sh0) % ((32'(i0) - v1) | 2'sh1))));
    end else begin
      if (((32'(i0) ? (v0 ? 32'(i0) : 32'(i0)) : (2'h1 ? v2 : v2)) ~^ v2)) begin
        v0--;
        v2[22:8] = a2;
        v1 |= ((32'(i0) % (v1 | 2'sh1)) || 4'h8);
      end else begin
        v1[11:3] = {($unsigned(3'(32'(i0))) ? v2 : {2{v0[0:0]}}), (({32'(i0), 32'(i0), v2} | a1) | ((v2 & v2) <= a2))};
        v1[11:11] = v0;
        v0 = (v1[{3'(a3)} +: 8] && (32'($countones((a1 && v2))) >>> (6'((32'(i0))))));
      end
      v2 = (({3{(16'hffff ? 32'(i0) : 32'(i0))}} + ((8'hef < a2) << (5'((32'(i0)))))) % ((((v2 ? 1'sh0 : 32'(i0)) && a0) - (32'($countones(a1)) - (+ 2'h2))) | 2'sh1));
    end
    for (int i1 = 3; i1 >= 0; i1--) begin
      if ((~^ $signed((~ 3'h0)))) begin
        v0[0:0] = (($signed((v2 <<< (4'((v2))))) | ($signed(a0) & v0)) - (((16'hffff * v0) - (| 32'(i0))) < ((~ a2) / (32'($countones(32'(i1))) | 2'sh1))));
      end
    end
  end
  ov0 = v0; ov1 = v1; ov2 = v2;
 end
endmodule
