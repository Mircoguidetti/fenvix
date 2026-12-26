module b2(input clk, input [7:0] a, output logic [7:0] q, output logic [1:0][3:0] v);
  typedef struct packed {logic [4:0] h; logic [2:0] l;} st;
  st r;
  always_ff @(posedge clk) begin
    r <= a;
    if (a[0]) r.l[2] <= 1'b0;
    v[0][3] <= a[1]; v[0][2:0] <= a[4:2]; v[1] <= a[3:0];
  end
  assign q = r;
endmodule
