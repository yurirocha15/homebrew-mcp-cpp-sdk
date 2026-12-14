class McpCppSdk < Formula
  desc "Model Context Protocol C++ SDK"
  homepage "https://github.com/yurirocha15/mcp-cpp-sdk"
  url "https://github.com/yurirocha15/mcp-cpp-sdk/releases/download/v0.5.0/mcp-cpp-sdk-0.5.0.tar.gz"
  sha256 "623438221dd09a35b0b99745d547426c34967fc78cb1b69c762c727ea45502f3"
  license "Apache-2.0"

  bottle do
    root_url "https://ghcr.io/v2/yurirocha15/mcp-cpp-sdk"
    sha256 cellar: :any, arm64_sequoia: "3a3b5d8764da4467f60cffb300d27d05ec9641f65df84da89fdae311613cc3ea"
    sha256 cellar: :any, arm64_linux:   "ab972aea7a2745a9f51e7a767e9c9cdef4e0b25c1d5c3c02c725612555774c77"
    sha256 cellar: :any, x86_64_linux:  "854a7c001f03971fade8fa12fea653d505f178be69842a3c0bf0996447da4cca"
  end

  depends_on "cmake" => :build
  depends_on "googletest" => :build
  depends_on "ninja" => :build
  depends_on "boost"
  depends_on "nlohmann-json"
  depends_on "openssl@3"

  def install
    args = std_cmake_args + %w[
      -DMCP_CPP_SDK_BUILD_SHARED=ON
      -DMCP_CPP_SDK_BUILD_STATIC=ON
      -DBUILD_TESTING=ON
      -DBUILD_EXAMPLES=OFF
      -DBUILD_DOCS=OFF
    ]
    system "cmake", "-S", ".", "-B", "build", "-G", "Ninja", *args
    system "cmake", "--build", "build"
    # Superenv compiles with -w, which hides the deprecation error that test expects.
    system "ctest", "--test-dir", "build", "--output-on-failure", "-E", "^mcp-deprecated-call$"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"CMakeLists.txt").write <<~CMAKE
      cmake_minimum_required(VERSION 3.20)
      project(mcp_cpp_sdk_consumer LANGUAGES CXX)
      find_package(mcp-cpp-sdk CONFIG REQUIRED COMPONENTS shared static)
      add_executable(shared-consumer main.cpp)
      target_link_libraries(shared-consumer PRIVATE mcp::sdk_shared)
      add_executable(static-consumer main.cpp)
      target_link_libraries(static-consumer PRIVATE mcp::sdk_static)
    CMAKE
    (testpath/"main.cpp").write <<~CPP
      #include <mcp/mcp.hpp>
      int main() { return mcp::version().empty() ? 1 : 0; }
    CPP
    system "cmake", "-S", ".", "-B", "build", "-DCMAKE_PREFIX_PATH=#{prefix}"
    system "cmake", "--build", "build"
    system "./build/shared-consumer"
    system "./build/static-consumer"
  end
end
