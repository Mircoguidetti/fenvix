// struct unpacked-array pipeline in one module: valid as wire at stage 0; mixed at struct fields level (element half reg half wire is allowed to stop)
typedef struct packed {logic v; logic [3:0] id; logic [15:0] d;} b_t;
module sys4 #(parameter L=6)(input clk, input rst, input logic iv, input logic [3:0] iid, input logic [15:0] id, input logic stall, output logic ov, output logic [3:0] oid, output logic [15:0] od, output logic [L:0] busy);
  b_t p [L+1];
  assign p[0].v = iv & ~stall; assign p[0].id = iid; assign p[0].d = id;
  for (genvar i=0;i<L;i++) begin : s
    always_ff @(posedge clk) begin
      if (rst) p[i+1].v <= 0; else if (!stall) p[i+1].v <= p[i].v;
      if (!stall & p[i].v) begin p[i+1].id <= p[i].id; p[i+1].d <= {p[i].d[14:0], p[i].d[15]} + 16'(i); end
    end
  end
  assign {ov,oid,od} = p[L];
  always_comb for (int i=0;i<=L;i++) busy[i]=p[i].v;
endmodule
