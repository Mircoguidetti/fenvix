// strange widths: part selects down, nested packed, cast, streaming, inside, wildcard
module e05(input logic clk, input logic [0:31] a, input logic [3:0][1:0][3:0] m, input logic [4:0] i, output logic [7:0] x, y, z, output logic [31:0] st, output logic p, output logic [3:0][1:0][3:0] mo, output logic [5:0] cnt, output logic [2:0] pr);
  assign x = a[i[4:2] * 4 +: 8]; assign y = a[(5'd31 - i[2:0]) -: 8]; assign z = m[i[1:0]][i[2]] ^ m[3 - i[1:0]];
  assign st = {<<4{a}}; assign p = i inside {5'd3, [5'd7:5'd12], 5'b1?0?1};
  always_ff @(posedge clk) begin mo <= mo; mo[i[1:0]][i[4]] <= a[8:11]; mo[~i[1:0]][~i[4]][i[3:2]] <= a[i]; end
  always_comb begin cnt = '0; foreach (a[j]) cnt += 6'(a[j]); end
  always_comb begin pr = 7; priority casez (a[24:31]) 8'b1???????: pr = 0; 8'b01??????: pr = 1; 8'b001?????: pr = 2; 8'b0001????: pr = 3; default: pr = 5; endcase end
endmodule
