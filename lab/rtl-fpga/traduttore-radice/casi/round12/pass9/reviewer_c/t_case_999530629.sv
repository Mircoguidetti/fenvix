// piece g_beh
typedef struct packed {logic signed [3:0] a; logic [1:0][2:0] b; logic v;} st_t;
typedef enum logic [1:0] {E0,E1=2,E2=3} en_t;
module case_999530629_u0(input clk, input rst, input [95:0] i0, input [8:0] i1, input [3:0] ix, output logic [99:0] or0, output logic signed [0:0] or1, output logic [6:0] or2, output logic signed [7:0] or3, output logic [7:0] oa, output logic [31:0] os, output logic [0:0] ow0, output logic [47:0] ow1, output logic [32:0] ow2);
 logic [99:0] r0;
 logic signed [0:0] r1;
 logic [6:0] r2;
 logic signed [7:0] r3;
 logic [95:0] t0;
 logic [8:0] t1;
 logic [30:0] t2;
 logic [0:0] w0;
 logic signed [47:0] w1;
 logic [32:0] w2;
 logic [7:0] arr[3]; st_t sr;
 function automatic logic [127:0] fn(input signed [8:0] a, input [69:0] b);
  logic [127:0] x; x = a + b;
  if (b[0]) return x & 12;
  for (int q=0;q<2;q++) begin x = {x, x[127]}; if (x[0]) return x; x = x ^ q; end
  return x;
 endfunction
 task automatic tk(input [8:0] a, output [69:0] b); b = ~a; if (a[0]) b = a >> 1; endtask
 assign w0 = (29'h1838063d || i0[6]);
 always_comb begin
  w1 = (r1 | sr.b[1]);
  w1[29:16] = r0[86:58];
  w1 = (i1 ^ $countones(r3));
 end
 always_comb begin
  w2 = (r0 | w0);
  w2[13:1] = ((2'h3 + ix) >>> ix);
  case (ix[1:0])
   0: begin
    for (int k1=0; k1<6; k1++) begin
     w2 = (signed'(w1) > (r0 - r1));
     w2[ix[2:0]] = signed'(w0);
     w2[1] = (fn(r0,i0) << ix[1:0]);
    end
    w2 = $signed({1'b0,i0});
   end
   default: w2 = (fn(w1,r1) | (-9 ^ w1));
  endcase
  for (int k2=0; k2<5; k2++) begin
   w2[19:5] = (r3[0] || (r0 <<< ix));
   if (r1) begin
    w2 = (i1 ? (9'sh1dc ^ 38) : r0[ix[1:0]+31-:32]);
    w2[15] = $unsigned(signed'(sr.a));
   end
   if (fn(r3,r1)) begin
    w2[12:7] = ((ix - k2) >>> ix[1:0]);
    w2 = fn($signed(r3),(sr.b[ix[0:0]] + k2));
   end else begin
    w2[ix[0:0]+14-:15] = $signed(i1);
   end
   if ((sr.a + r3)) continue;
   w2 = fn(i0,(ix + w0));
  end
 end
 always_ff @(posedge clk) begin
  if (rst) begin r0 <= 0; r1 <= 2; sr <= '0; for(int z=0;z<3;z++) arr[z] <= z; end else begin
  t0 = (i1 inside {6,[3:171],8'd160});
  t1 = (arr[ix[0]] ^ arr[ix[0:0]]);
  t2 = 31'((sr.a - ix));
   t2 = $unsigned(r0);
   arr[1] <= (ix % 8);
   if ({1{r0}}) sr.a <= (ix % 6);
   sr.b <= (i0 inside {2,[2:168],8'd178});
   sr.v <= t1;
  end
 end
 always_ff @(posedge clk) begin
  if (rst) begin r2 <= 4; r3 <= 5; end else begin
   r2[ix[0:0]+0-:1] <= ((ix % 4) - ^(w1));
   r2 <= (|(signed'(r3)) > $signed((ix - r2)));
   r3[0] <= $signed($signed((r2 inside {4,[3:124],8'd189})));
  end
 end
 assign or0 = r0;
 assign or1 = r1;
 assign or2 = r2;
 assign or3 = r3;
 assign ow0 = w0;
 assign ow1 = w1;
 assign ow2 = w2;
 assign oa = arr[ix[0]]; assign os = sr;
endmodule

module case_999530629(input clk, input clk2, input rst_n, input en, input [15:0] d, input [7:0] e, output [99:0] o_w0_or0, output [0:0] o_w0_or1, output [6:0] o_w0_or2, output [7:0] o_w0_or3, output [7:0] o_w0_oa, output [31:0] o_w0_os, output [0:0] o_w0_ow0, output [47:0] o_w0_ow1, output [32:0] o_w0_ow2, output [99:0] o_w1_or0, output [0:0] o_w1_or1, output [6:0] o_w1_or2, output [7:0] o_w1_or3, output [7:0] o_w1_oa, output [31:0] o_w1_os, output [0:0] o_w1_ow0, output [47:0] o_w1_ow1, output [32:0] o_w1_ow2);
  reg half = 0; always @(posedge clk) half <= ~half;
  reg open2 = 0; always @(negedge clk) open2 <= en; wire gate2 = clk & open2;
  wire [23:0] bus0 = {d, e};
  wire [99:0] w0_or0;
  wire [0:0] w0_or1;
  wire [6:0] w0_or2;
  wire [7:0] w0_or3;
  wire [7:0] w0_oa;
  wire [31:0] w0_os;
  wire [0:0] w0_ow0;
  wire [47:0] w0_ow1;
  wire [32:0] w0_ow2;
  case_999530629_u0 u0(.clk(~clk), .rst(~rst_n), .i0(bus0[23:0]), .i1(bus0[18:10] ^ {d, e}), .ix(bus0[3:0]), .or0(w0_or0), .or1(w0_or1), .or2(w0_or2), .or3(w0_or3), .oa(w0_oa), .os(w0_os), .ow0(w0_ow0), .ow1(w0_ow1), .ow2(w0_ow2));
  wire [261:0] bus1 = {w0_or0, w0_or1, w0_or2, w0_or3, w0_oa, w0_os, w0_ow0, w0_ow1, w0_ow2, bus0};
  wire [99:0] w1_or0;
  wire [0:0] w1_or1;
  wire [6:0] w1_or2;
  wire [7:0] w1_or3;
  wire [7:0] w1_oa;
  wire [31:0] w1_os;
  wire [0:0] w1_ow0;
  wire [47:0] w1_ow1;
  wire [32:0] w1_ow2;
  case_999530629_u0 u1(.clk(gate2), .rst(~rst_n), .i0(bus1[188:93]), .i1(bus1[203:195] ^ {d, e}), .ix(bus1[116:113] ^ {d, e}), .or0(w1_or0), .or1(w1_or1), .or2(w1_or2), .or3(w1_or3), .oa(w1_oa), .os(w1_os), .ow0(w1_ow0), .ow1(w1_ow1), .ow2(w1_ow2));
  assign o_w0_or0 = w0_or0;
  assign o_w0_or1 = w0_or1;
  assign o_w0_or2 = w0_or2;
  assign o_w0_or3 = w0_or3;
  assign o_w0_oa = w0_oa;
  assign o_w0_os = w0_os;
  assign o_w0_ow0 = w0_ow0;
  assign o_w0_ow1 = w0_ow1;
  assign o_w0_ow2 = w0_ow2;
  assign o_w1_or0 = w1_or0;
  assign o_w1_or1 = w1_or1;
  assign o_w1_or2 = w1_or2;
  assign o_w1_or3 = w1_or3;
  assign o_w1_oa = w1_oa;
  assign o_w1_os = w1_os;
  assign o_w1_ow0 = w1_ow0;
  assign o_w1_ow1 = w1_ow1;
  assign o_w1_ow2 = w1_ow2;
endmodule
