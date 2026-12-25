// piece g_beh
typedef struct packed {logic signed [3:0] a; logic [2:0][2:0] b; logic v;} st_t;
typedef enum logic [1:0] {E0,E1=2,E2=3} en_t;
module case_999530352_u0(input clk, input rst, input [1:0] i0, input [11:0] i1, input [2:0] ix, output logic [0:0] or0, output logic [127:0] or1, output logic [12:0] oa, output logic [31:0] os, output logic [95:0] ow0);
 logic [0:0] r0;
 logic [127:0] r1;
 logic signed [95:0] t0;
 logic [69:0] t1;
 logic [95:0] w0;
 logic signed [12:0] arr[5]; st_t sr;
 function automatic logic [1:0] fn(input [7:0] a, input [64:0] b);
  logic [1:0] x; x = a ^ b;
  if (b[0]) return x | 97;
  for (int q=0;q<5;q++) begin x = {x, x[1]}; if (x[0]) x += a; x = x ^ q; end
  return x;
 endfunction
 task automatic tk(input [7:0] a, output [64:0] b); b = ~a; if (a[0]) b = a >> 1; endtask
 always_comb begin
  w0 = (sr.a - r1);
  if (i0) begin
   w0[83] = (~(sr) >>> 4);
  end else begin
   unique case (ix)
    0: begin
     w0[ix[2:0]+:20] = (15'h49b5 + sr.v);
    end
    1: begin
     w0 = (i0 - i1);
    end
    2: begin
     w0 = (sr.a * ix);
     w0 = (2'h0 ^ arr[ix[0]]);
     w0 = (sr < (7'sh7f * 21));
    end
    3: begin
     w0[ix[1:0]] = $signed({1'b0,r0});
     w0[ix[0:0]+38-:39] = (~(int'(sr.a)) inside {0,[4:155],8'd168});
    end
    default: w0[ix[2:0]] = ((ix / 1) >> 12);
   endcase
  end
  w0 = fn(r0,r1);
  case (ix)
   0: begin
    w0 = ((i1 + i0) - $signed({1'b0,i0}));
    casez (ix)
     4'b?1?0: begin
      w0[ix[1:0]+12-:13] = (r1 inside {1,[4:100],8'd88});
     end
     2: begin
      w0[13:7] = (ix / 9);
      w0[ix[1:0]+30-:31] = (ix % 7);
     end
     3: begin
      w0[35] = ((int'(sr.a) + r0) + (36'sh57a871247 << ix[1:0]));
      w0 = ((ix ? i0 : r0) inside {3,[2:60],8'd3});
     end
     default: w0 = |(10'ha4);
    endcase
    for (int k1=0; k1<2; k1++) begin
     w0[89:54] = ((r1 || i1) != signed'(k1));
     if (k1) continue;
     w0 = {2{i0}};
    end
   end
   1: begin
    w0[ix[0:0]] = ((r1 * r1) - r1);
    w0 = (9'ha5 < i0);
   end
   2: begin
    w0[ix[0:0]+:7] = ((r1 & ix) - (i1 ? i0 : i1));
    w0[ix[1:0]+:14] = (i0 ? (i0 - r1) : (i1 - i0));
    for (int k2=0; k2<3; k2++) begin
     w0[ix[0:0]] = r1[80:28];
     w0 = signed'(k2);
     w0 = ((r0 + r0) << 14);
     if ((r0 == ix)) continue;
     w0[63:16] = (r1 + signed'(r0));
    end
   end
   3: begin
    w0 = (r1 ? signed'(ix) : i0);
   end
   default: w0[88:46] = (signed'(37'h980bd0962) - ix[0]);
  endcase
 end
 always_ff @(posedge clk or posedge rst) begin
  if (rst) begin r0 <= 8; sr <= '0; for(int z=0;z<5;z++) arr[z] <= z; end else begin
  t0 = ix[1];
  t1 = ((sr - i1) + (w0 < r0));
   tk(ix, t1);
   if (-2) begin
    if ((ix % 6)) begin
     case (sr.a)
      3: begin
       r0 <= ((t0 >= 17'h48fc) || (r0 || r1));
       r0 <= r1[ix[0:0]+:10];
       r0 <= 1'((arr[ix[0]] ^ sr));
      end
      default: r0 <= (t1 - w0);
     endcase
     r0 <= (ix / 9);
     if (38'h36f9eb54f3) begin
      r0 <= 17'(34'(r1));
      r0 <= i1[ix[2:0]+:2];
     end
    end
    for (int k3=0; k3<4; k3++) begin
     arr[1] <= $countones(r1);
     if (32'h60e52d8e) begin
      r0 <= {1{i0}};
     end else begin
      r0 <= ix[ix[0:0]];
      r0 <= $unsigned(r1[ix[1:0]]);
     end
    end
   end else begin
    t0 ^= fn($unsigned(i1),(6'hc ? t0 : 17));
    r0 <= (ix / 6);
   end
   arr[ix[0]] <= (i0 <= fn(t0,int'(sr.a)));
   if (signed'(r0)) sr.a <= fn(i1[9:9],(-5 ? r1 : i1));
   sr.b <= (sr.a - r1);
   sr.v <= $signed({1'b0,ix});
  end
 end
 always_ff @(posedge clk or posedge rst) begin
  if (rst) begin r1 <= 4; end else begin
   r1 <= (((sr.a + r1) + i1) + 22'(w0));
   r1[44] <= (sr.a * (w0 inside {0,[2:95],8'd33}));
  end
 end
 assign or0 = r0;
 assign or1 = r1;
 assign ow0 = w0;
 assign oa = arr[ix[0:0]]; assign os = sr;
endmodule

module case_999530352(input clk, input clk2, input rst_n, input en, input [15:0] d, input [7:0] e, output [0:0] o_w0_or0, output [127:0] o_w0_or1, output [12:0] o_w0_oa, output [31:0] o_w0_os, output [95:0] o_w0_ow0, output [0:0] o_w1_or0, output [127:0] o_w1_or1, output [12:0] o_w1_oa, output [31:0] o_w1_os, output [95:0] o_w1_ow0);
  reg half = 0; always @(posedge clk) half <= ~half;
  wire [23:0] bus0 = {d, e};
  wire [0:0] w0_or0;
  wire [127:0] w0_or1;
  wire [12:0] w0_oa;
  wire [31:0] w0_os;
  wire [95:0] w0_ow0;
  case_999530352_u0 u0(.clk(clk2), .rst(~rst_n), .i0(bus0[23:22] ^ {d, e}), .i1(bus0[11:0]), .ix(bus0[17:15] ^ {d, e}), .or0(w0_or0), .or1(w0_or1), .oa(w0_oa), .os(w0_os), .ow0(w0_ow0));
  wire some0 = w0_or0[0];
  wire [293:0] bus1 = {w0_or0, w0_or1, w0_oa, w0_os, w0_ow0, bus0};
  wire [0:0] w1_or0;
  wire [127:0] w1_or1;
  wire [12:0] w1_oa;
  wire [31:0] w1_os;
  wire [95:0] w1_ow0;
  case_999530352_u0 u1(.clk(some0), .rst(~rst_n), .i0(bus1[24:23]), .i1(bus1[58:47]), .ix(bus1[169:167] ^ {d, e}), .or0(w1_or0), .or1(w1_or1), .oa(w1_oa), .os(w1_os), .ow0(w1_ow0));
  assign o_w0_or0 = w0_or0;
  assign o_w0_or1 = w0_or1;
  assign o_w0_oa = w0_oa;
  assign o_w0_os = w0_os;
  assign o_w0_ow0 = w0_ow0;
  assign o_w1_or0 = w1_or0;
  assign o_w1_or1 = w1_or1;
  assign o_w1_oa = w1_oa;
  assign o_w1_os = w1_os;
  assign o_w1_ow0 = w1_ow0;
endmodule
