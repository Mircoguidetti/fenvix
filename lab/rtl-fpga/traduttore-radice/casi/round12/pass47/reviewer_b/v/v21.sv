module v21_s(input ck, arn, output srn); reg [1:0] f; always @(posedge ck, negedge arn) if (!arn) f <= 0; else f <= {f[0], 1'b1}; assign srn = f[1]; endmodule
module v21(input logic ck, arn, d, output logic q); logic srn; v21_s r(.ck, .arn, .srn); always_ff @(posedge ck or negedge srn) if (!srn) q <= 0; else q <= q ^ d; endmodule
