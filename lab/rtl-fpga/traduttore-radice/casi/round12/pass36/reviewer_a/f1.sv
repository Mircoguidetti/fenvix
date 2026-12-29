// lockup latch scan, set/reset async both, clock enable with ternary, sync reset overrides, shadow regs with two clocks
module f1(input logic ca, cb, rn, sn, si, se, input logic [3:0] d, input logic ld, output logic [3:0] a, b, output logic so, output logic [7:0] cnt, output logic tg);
 logic lk; always_ff @(posedge ca or negedge rn or negedge sn) if (!rn) a <= 0; else if (!sn) a <= 4'hf; else if (se) a <= {a[2:0],si}; else if (ld) a <= d;
 always_latch if (!ca) lk = a[3]; always_ff @(posedge cb or negedge rn) if (!rn) b <= 0; else b <= se ? {b[2:0],lk} : a ^ d; assign so = b[3];
 always_ff @(posedge cb) if (!rn) cnt <= 0; else cnt <= ld ? {d,d} : cnt - 1'b1; always_ff @(negedge ca) tg <= tg ^ (^b); endmodule
