package fpn; typedef struct packed { int unsigned exp_bits; int unsigned man_bits; } fp_encoding_t; localparam int unsigned NUM = 5; typedef enum logic [2:0] { FP32 = 'd0, FP64 = 'd1, FP16 = 'd2, FP8 = 'd3, FP16ALT = 'd4 } fp_format_e;
 localparam fp_encoding_t [0:NUM-1] FP_ENCODINGS = '{ '{8, 23}, '{11, 52}, '{5, 10}, '{5, 2}, '{8, 7} };
 function automatic int unsigned fp_width(fp_format_e fmt); return FP_ENCODINGS[fmt].exp_bits + FP_ENCODINGS[fmt].man_bits + 1; endfunction endpackage
module fpn_top #(parameter fpn::fp_format_e F = fpn::FP16ALT, localparam int unsigned W = fpn::fp_width(F))(input clk, input [W-1:0] a, output logic [W-1:0] q); always_ff @(posedge clk) q <= {a[W-1] ^ 1'b1, a[W-2:0]}; endmodule
