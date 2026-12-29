module t(input clk, rst, input [7:0] d, input v, output logic [7:0] o, output logic ov, output logic [2:0] run, output logic [0:15] map, output logic [11:4] w, output logic signed [3:-4] fx);
  logic [7:0] hist [0:3]; logic [7:0] last; int unsigned k; typedef enum logic [1:0] {A = 2, B = 0, C = 3} e; e s; bit [3:0] two;
  always_ff @(posedge clk, posedge rst) if (rst) begin s <= A; run <= 0; hist <= '{8'h1, 8'h2, 8'hff, 8'hff}; map <= 0; w <= 8'h81; fx <= 0; two <= 0; ov <= 0; o <= 0; end else begin ov <= 0; two <= two + 3; if (v) begin
    hist[1:3] <= hist[0:2]; hist[0] <= d; map[d[3:0]] <= ~map[d[3:0]]; w[7:4] <= d[7:4]; w[11 -: 4] <= w[7 -: 4]; fx[-1 -: 4] <= d; fx[3:0] <= fx[3:0] + $signed(d[5:4]);
    for (int i = 0; i < 4; i++) begin if (hist[i] == d) begin o <= 8'(i) | 8'h80; ov <= 1; break; end if (i == 3) begin o <= d; ov <= &run; end end
    unique if (d == hist[0]) run <= run + 1'b1; else if (d < 8'h20) run <= '0; else run <= 3'(run >> 1); s <= s.next(); end end
endmodule
