//@ bo_write_wide - clk=2
module bo_write_wide(input clk, input we, input [31:0] i, input [2:0] k, input [7:0] d, output [7:0] o); logic [7:0] m [0:7]; always_ff @(posedge clk) if (we) m[i] <= d; assign o = m[k]; endmodule
//@ bo_write_one_more - clk=2
module bo_write_one_more(input clk, input we, input [3:0] i, input [2:0] k, input [7:0] d, output [7:0] o); logic [7:0] m [0:7]; always_ff @(posedge clk) if (we) m[i] <= d; assign o = m[k]; endmodule
//@ bo_write_six - clk=2
module bo_write_six(input clk, input we, input [2:0] i, k, input [7:0] d, output [7:0] o); logic [7:0] m [0:5]; always_ff @(posedge clk) if (we) m[i] <= d; assign o = k < 6 ? m[k] : 0; endmodule
//@ bo_write_six_wide - clk=2
module bo_write_six_wide(input clk, input we, input [7:0] i, input [2:0] k, input [7:0] d, output [7:0] o); logic [7:0] m [0:5]; always_ff @(posedge clk) if (we) m[i] <= d; assign o = k < 6 ? m[k] : 0; endmodule
//@ bo_write_from_two - clk=2
module bo_write_from_two(input clk, input we, input [3:0] i, input [2:0] k, input [7:0] d, output [7:0] o); logic [7:0] m [2:9]; always_ff @(posedge clk) if (we) m[i] <= d; assign o = m[4'(k) + 4'd2]; endmodule
//@ bo_write_sum - clk=2
module bo_write_sum(input clk, input we, input [2:0] i, j, k, input [7:0] d, output [7:0] o); logic [7:0] m [0:7]; always_ff @(posedge clk) if (we) m[i + j] <= d; assign o = m[k]; endmodule
//@ bo_write_sum_wide - clk=2
module bo_write_sum_wide(input clk, input we, input [2:0] i, j, k, input [7:0] d, output [7:0] o); logic [7:0] m [0:7]; always_ff @(posedge clk) if (we) m[4'(i) + 4'(j)] <= d; assign o = m[k]; endmodule
//@ bo_write_integer - clk=2
module bo_write_integer(input clk, input we, input [3:0] i, input [2:0] k, input [7:0] d, output [7:0] o); logic [7:0] m [0:7]; integer n; always_ff @(posedge clk) begin n = i; if (we) m[n] <= d; end assign o = m[k]; endmodule
//@ bo_write_minus - clk=2
module bo_write_minus(input clk, input we, input [2:0] i, k, input [7:0] d, output [7:0] o); logic [7:0] m [0:7]; int n; always_comb n = int'(i) - 1; always_ff @(posedge clk) if (we) m[n] <= d; assign o = m[k]; endmodule
//@ bo_write_blocking - clk=2
module bo_write_blocking(input clk, input we, input [4:0] i, input [2:0] k, input [7:0] d, output [7:0] o); logic [7:0] m [0:7]; always @(posedge clk) if (we) m[i] = d; assign o = m[k]; endmodule
//@ bo_write_comb - clk=2
module bo_write_comb(input clk, input [4:0] i, input [2:0] k, input [7:0] d, output logic [7:0] o); logic [7:0] m [0:7]; always_comb begin for (int n = 0; n < 8; n++) m[n] = 8'(n); m[i] = d; o = m[k]; end endmodule
//@ bo_write_two_dims - clk=2
module bo_write_two_dims(input clk, input we, input [2:0] i, j, input [1:0] k, l, input [7:0] d, output [7:0] o); logic [7:0] m [0:3][0:3]; always_ff @(posedge clk) if (we) m[i][j] <= d; assign o = m[k][l]; endmodule
//@ bo_write_byte_of_word - clk=2
module bo_write_byte_of_word(input clk, input we, input [3:0] i, input [1:0] k, input [2:0] b, input [7:0] d, output [31:0] o); logic [31:0] m [0:3]; always_ff @(posedge clk) if (we) m[i[1:0]][b * 8 +: 8] <= d; assign o = m[k]; endmodule
//@ bo_bit_wide - clk=2
module bo_bit_wide(input clk, input [5:0] i, input d, input [15:0] a, output logic [15:0] o); always_comb begin o = a; o[i] = d; end endmodule
//@ bo_bit_six - clk=2
module bo_bit_six(input clk, input [2:0] i, input d, input [5:0] a, output logic [5:0] o); always_comb begin o = a; o[i] = d; end endmodule
//@ bo_bit_reg - clk=2
module bo_bit_reg(input clk, input [5:0] i, input d, output logic [15:0] o); always_ff @(posedge clk) o[i] <= d; endmodule
//@ bo_part_up - clk=2
module bo_part_up(input clk, input [4:0] i, input [7:0] d, input [15:0] a, output logic [15:0] o); always_comb begin o = a; o[i +: 8] = d; end endmodule
//@ bo_part_down - clk=2
module bo_part_down(input clk, input [4:0] i, input [7:0] d, input [15:0] a, output logic [15:0] o); always_comb begin o = a; o[i -: 8] = d; end endmodule
//@ bo_part_down_32 - clk=2
module bo_part_down_32(input clk, input [4:0] i, input [2:0] d, input [31:0] a, output logic [31:0] o); always_comb begin o = a; o[i -: 3] = d; end endmodule
//@ bo_part_up_32 - clk=2
module bo_part_up_32(input clk, input [4:0] i, input [2:0] d, input [31:0] a, output logic [31:0] o); always_comb begin o = a; o[i +: 3] = d; end endmodule
//@ bo_part_wide - clk=2
module bo_part_wide(input clk, input [6:0] i, input [7:0] d, input [99:0] a, output logic [99:0] o); always_comb begin o = a; o[i +: 8] = d; end endmodule
//@ bo_part_wide_down - clk=2
module bo_part_wide_down(input clk, input [6:0] i, input [7:0] d, input [99:0] a, output logic [99:0] o); always_comb begin o = a; o[i -: 8] = d; end endmodule
//@ bo_part_reg - clk=2
module bo_part_reg(input clk, input [4:0] i, input [7:0] d, output logic [15:0] o); always_ff @(posedge clk) o[i +: 8] <= d; endmodule
//@ bo_part_packed - clk=2
module bo_part_packed(input clk, input [2:0] i, input [7:0] d, input [31:0] a, output logic [3:0][7:0] o); always_comb begin o = a; o[i] = d; end endmodule
//@ bo_part_packed_five - clk=2
module bo_part_packed_five(input clk, input [2:0] i, input [7:0] d, input [39:0] a, output logic [4:0][7:0] o); always_comb begin o = a; o[i] = d; end endmodule
//@ bo_part_signed - clk=2
module bo_part_signed(input clk, input signed [3:0] i, input [3:0] d, input [15:0] a, output logic [15:0] o); always_comb begin o = a; o[i +: 4] = d; end endmodule
//@ bo_read_up - clk=2
module bo_read_up(input clk, input [3:0] i, input [15:0] a, output [7:0] o); assign o = a[i +: 8]; endmodule
//@ bo_read_down - clk=2
module bo_read_down(input clk, input [3:0] i, input [15:0] a, output [7:0] o); assign o = a[i -: 8]; endmodule
//@ bo_read_signed - clk=2
module bo_read_signed(input clk, input signed [3:0] i, input [15:0] a, output [7:0] o); assign o = a[i +: 8]; endmodule
//@ st_fn_reads_reg - clk=2
module st_fn_reads_reg(input clk, input [7:0] a, b, output logic [7:0] y); logic [7:0] g = 0; always_ff @(posedge clk) g <= g + b; function [7:0] f(input [7:0] x); f = x ^ g; endfunction always @* y = f(a); endmodule
//@ st_fn_reads_input - clk=2
module st_fn_reads_input(input clk, input [7:0] a, b, output logic [7:0] y); function [7:0] f(input [7:0] x); f = x ^ b; endfunction always @* y = f(a); endmodule
//@ st_fn_comb - clk=2
module st_fn_comb(input clk, input [7:0] a, b, output logic [7:0] y); function [7:0] f(input [7:0] x); f = x ^ b; endfunction always_comb y = f(a); endmodule
//@ st_task_reads - clk=2
module st_task_reads(input clk, input [7:0] a, b, output logic [7:0] y); task t(input [7:0] x, output [7:0] z); z = x + b; endtask always @* t(a, y); endmodule
//@ st_fn_assign - clk=2
module st_fn_assign(input clk, input [7:0] a, b, output [7:0] y); function [7:0] f(input [7:0] x); f = x ^ b; endfunction assign y = f(a); endmodule
//@ st_list_short - clk=2
module st_list_short(input clk, input [7:0] a, b, output logic [7:0] y); always @(a) y = a ^ b; endmodule
//@ st_list_part - clk=2
module st_list_part(input clk, input [7:0] a, b, output logic [7:0] y); always @(a[3:0] or b[0]) y = a ^ b; endmodule
//@ st_fn_no_args - clk=2
module st_fn_no_args(input clk, input [7:0] a, output logic [7:0] y); function [7:0] f(input dummy); f = ~a; endfunction always @* y = f(1'b0); endmodule
