/* eslint-disable @typescript-eslint/no-var-requires */
/* eslint-disable no-undef */
const path = require('path');
const serverlessWebpack = require('serverless-webpack');
const ForkTsCheckerWebpackPlugin = require('fork-ts-checker-webpack-plugin');
const { TsconfigPathsPlugin } = require('tsconfig-paths-webpack-plugin');
const nodeExternals = require('webpack-node-externals');

const options = serverlessWebpack.lib.webpack.isLocal ? {
  mode: 'development',
  minimize: false,
  transpileOnly: false
} : {
  mode: 'production',
  minimize: true,
  transpileOnly: true
};

const webpackOptions = {
  entry: serverlessWebpack.lib.entries,
  target: 'node',
  externals: ['aws-sdk', nodeExternals()],
  mode: options.mode,
  devtool: 'source-map',
  optimization: {
    minimize: options.minimize,
    usedExports: true
  },
  resolve: {
    extensions: ['.cjs', '.mjs', '.js', '.ts'],
    plugins: [
      new TsconfigPathsPlugin()
    ]
  },
  plugins: [
    new ForkTsCheckerWebpackPlugin()
  ],
  performance: {
    hints: 'warning'
  },
  module: {
    rules: [
      {
        test: /\.ts$/,
        loader: 'ts-loader',
        options: {
          transpileOnly: options.transpileOnly,
          experimentalFileCaching: true
        }
      },
      {
        test: /\.sql$/,
        use: 'raw-loader'
      },
      {
        test: /\.html$/,
        use: 'raw-loader'
      }
    ]
  },
  node: {
    __dirname: false
  },
  output: {
    library: {
      type: 'commonjs'
    },
    path: path.resolve(__dirname, '.webpack'),
    filename: '[name].js',
    sourceMapFilename: '[file].map'
  }
};

module.exports = webpackOptions;
