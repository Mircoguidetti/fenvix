package pk_c_ze_forms_0;
typedef enum logic [2:0] {E0=3'd2, E1=3'd3, E2=3'd0, E3=3'd7, E4=3'd6} en;
typedef struct packed { logic [5:0] f; logic signed [7:0] g; logic [1:0] h; en e; } st;
typedef union packed { st s; logic [18:0] raw; logic [18:0][0:0] bits; } un;
localparam int TB [4] = '{6, -1, 192, 7}; localparam st K = '{f: 19, g: -1, h: '1, e: E1};
function automatic logic [7:0] mix(input logic [7:0] x, input logic signed [7:0] y, output logic c); logic [8:0] t; t = x + y; c = t[8]; return t[7:0] ^ {y[3:0], x[7:4]}; endfunction
function automatic st mk(logic [5:0] a, logic signed [7:0] b); mk = K; mk.f = a; mk.g = b >>> 1; if (a[0]) mk.e = E2; endfunction
endpackage
module c_ze_forms_0 import pk_c_ze_forms_0::*; (input logic clk, rst, input logic [7:0] a, input logic signed [7:0] b, input logic [11:0] w, input logic [2:0] sel, input logic [2:6] up, input logic [1:4] le, input logic [1:-2] ne, input st s, input un u, input st [2:0] sa, input logic [1:0][5:0] m2, output logic [31:0] o1, output logic [2:0] o2, output logic [7:0] o3, output logic signed [7:0] o4, output logic [35:0] o5, output logic [6:0] o6, output logic [0:0] o7);
logic rn; assign rn = !rst;
always_comb begin automatic int t = (b ~^ s.f); o1 = 12'sd1194; if ({sel, b}) o1 ^= a; else if (w[1]) begin t++; o1 = t; end else o1[0] = ^t; end
pk_c_ze_forms_0::en o2s; always_ff @(posedge clk) if (rst) o2s <= pk_c_ze_forms_0::E0; else case (o2s) pk_c_ze_forms_0::E0: if (le[2]) o2s <= pk_c_ze_forms_0::E1; pk_c_ze_forms_0::E1: o2s <= pk_c_ze_forms_0::en'(sel); default: o2s <= a[0] ? pk_c_ze_forms_0::E0 : pk_c_ze_forms_0::E1; endcase assign o2 = o2s;
always_ff @(posedge clk) if (rst) o3 <= '1; else o3 <= o3 - ne[1:-2];
always_ff @(posedge clk) if (rst) o4 <= 0; else if ((((12'sd199 >= s.f ? s.f : $signed(m2[sel[0]][3:1])) + 8'hd6) % 4'd5)) o4 <= o4 - ($unsigned(s.e) & {b, le[1:4]});
logic [35:0] o5m [4:0]; always_ff @(posedge clk) begin if (a[1]) o5m[a[4:2]] <= ((($signed(s.g) * s.f) % $signed(4'sd3)) % $signed(4'sd3)); end assign o5 = o5m[sel];
always_comb begin int k; o6 = 0; k = 0; do begin if (k == 6) begin k += 2; continue; end o6[k] = a[k % 8] ^ w[k % 12]; k++; end while (k < 7); end
always_comb begin automatic int t = 3'd1; o7 = ($unsigned(u.raw) >= s.e ? (s.f | (8'sd23 ~^ 3'sd1)) : s.h); unique0 if (le[2]) o7 >>= a; else if ((({s.e, sel} & (sa[sel[0]].g | m2[sel[0]][3:1])) & ne[1:-2])) begin t++; o7 = t; end else o7[0] = ^t; end
endmodule
