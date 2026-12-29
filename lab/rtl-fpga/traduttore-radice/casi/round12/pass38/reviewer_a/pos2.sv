module s3_none(input logic [15:0] a, input logic [3:0] i, n, input logic signed [2:0] s, input logic [15:0] sel, input logic [31:0] wsel, input logic en, output logic y);
 logic [7:-8] v; assign v=a; assign y = v[s];
endmodule
module s3_eq16(input logic [15:0] a, input logic [3:0] i, n, input logic signed [2:0] s, input logic [15:0] sel, input logic [31:0] wsel, input logic en, output logic y);
 logic [7:-8] v; assign v=a; assign y = (sel == 16'h1234) ? v[s] : 1'b0;
endmodule
module s3_eq32(input logic [15:0] a, input logic [3:0] i, n, input logic signed [2:0] s, input logic [15:0] sel, input logic [31:0] wsel, input logic en, output logic y);
 logic [7:-8] v; assign v=a; assign y = (wsel == 32'h40001234) ? v[s] : 1'b0;
endmodule
module s3_and(input logic [15:0] a, input logic [3:0] i, n, input logic signed [2:0] s, input logic [15:0] sel, input logic [31:0] wsel, input logic en, output logic y);
 logic [7:-8] v; assign v=a; assign y = (sel == 16'h1234 && en) ? v[s] : 1'b0;
endmodule
module s3_two(input logic [15:0] a, input logic [3:0] i, n, input logic signed [2:0] s, input logic [15:0] sel, input logic [31:0] wsel, input logic en, output logic y);
 logic [7:-8] v; assign v=a; assign y = (i == 4'd13 && n == 4'd13 && sel == 16'h77) ? v[s] : 1'b0;
endmodule
module s3_lt(input logic [15:0] a, input logic [3:0] i, n, input logic signed [2:0] s, input logic [15:0] sel, input logic [31:0] wsel, input logic en, output logic y);
 logic [7:-8] v; assign v=a; assign y = (sel < 16'h20) ? v[s] : 1'b0;
endmodule
module s3_ne(input logic [15:0] a, input logic [3:0] i, n, input logic signed [2:0] s, input logic [15:0] sel, input logic [31:0] wsel, input logic en, output logic y);
 logic [7:-8] v; assign v=a; assign y = (sel != 16'h1234) ? v[s] : 1'b0;
endmodule
module s3_g8(input logic [15:0] a, input logic [3:0] i, n, input logic signed [2:0] s, input logic [15:0] sel, input logic [31:0] wsel, input logic en, output logic y);
 logic [7:-8] v; assign v=a; assign y = (sel[7:0]==8'h55) ? v[s] : 1'b0;
endmodule
module avg_none(input logic [15:0] a, input logic [3:0] i, n, input logic signed [2:0] s, input logic [15:0] sel, input logic [31:0] wsel, input logic en, output logic y);
 logic [7:-8] v; assign v=a; assign y = v[(i + n) >> 1];
endmodule
module avg_eq16(input logic [15:0] a, input logic [3:0] i, n, input logic signed [2:0] s, input logic [15:0] sel, input logic [31:0] wsel, input logic en, output logic y);
 logic [7:-8] v; assign v=a; assign y = (sel == 16'h1234) ? v[(i + n) >> 1] : 1'b0;
endmodule
module avg_eq32(input logic [15:0] a, input logic [3:0] i, n, input logic signed [2:0] s, input logic [15:0] sel, input logic [31:0] wsel, input logic en, output logic y);
 logic [7:-8] v; assign v=a; assign y = (wsel == 32'h40001234) ? v[(i + n) >> 1] : 1'b0;
endmodule
module avg_and(input logic [15:0] a, input logic [3:0] i, n, input logic signed [2:0] s, input logic [15:0] sel, input logic [31:0] wsel, input logic en, output logic y);
 logic [7:-8] v; assign v=a; assign y = (sel == 16'h1234 && en) ? v[(i + n) >> 1] : 1'b0;
endmodule
module avg_two(input logic [15:0] a, input logic [3:0] i, n, input logic signed [2:0] s, input logic [15:0] sel, input logic [31:0] wsel, input logic en, output logic y);
 logic [7:-8] v; assign v=a; assign y = (i == 4'd13 && n == 4'd13 && sel == 16'h77) ? v[(i + n) >> 1] : 1'b0;
endmodule
module avg_lt(input logic [15:0] a, input logic [3:0] i, n, input logic signed [2:0] s, input logic [15:0] sel, input logic [31:0] wsel, input logic en, output logic y);
 logic [7:-8] v; assign v=a; assign y = (sel < 16'h20) ? v[(i + n) >> 1] : 1'b0;
endmodule
module avg_ne(input logic [15:0] a, input logic [3:0] i, n, input logic signed [2:0] s, input logic [15:0] sel, input logic [31:0] wsel, input logic en, output logic y);
 logic [7:-8] v; assign v=a; assign y = (sel != 16'h1234) ? v[(i + n) >> 1] : 1'b0;
endmodule
module avg_g8(input logic [15:0] a, input logic [3:0] i, n, input logic signed [2:0] s, input logic [15:0] sel, input logic [31:0] wsel, input logic en, output logic y);
 logic [7:-8] v; assign v=a; assign y = (sel[7:0]==8'h55) ? v[(i + n) >> 1] : 1'b0;
endmodule
