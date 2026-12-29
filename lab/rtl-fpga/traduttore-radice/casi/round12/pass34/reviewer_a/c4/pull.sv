module t(input a, oa, output y, z); tri1 w; tri0 v; assign w = oa ? a : 1'bz; bufif1 (v, a, oa); assign y = w, z = v; endmodule
